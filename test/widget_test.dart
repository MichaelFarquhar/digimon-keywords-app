import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodCall, MethodChannel, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:digimon_keywords_app/main.dart';

void main() {
  setUp(() => rootBundle.evict('assets/data/keyword_effects.json'));

  testWidgets('Search filters keywords and clears the query', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('Blocker'), findsOneWidget);
    expect(find.text('KEYWORD EFFECTS'), findsNothing);
    final input = find.byType(TextField);
    await tester.enterText(input, 'deleted');
    await tester.pumpAndSettle();
    expect(find.text('Blocker'), findsNothing);
    expect(find.text('Jamming'), findsOneWidget);
    await tester.enterText(input, 'blocker');
    await tester.pumpAndSettle();
    expect(find.text('Blocker'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(input).controller!.text, isEmpty);
    expect(tester.widget<TextField>(input).focusNode!.hasFocus, isTrue);
    tester.testTextInput.log.clear();
    final press = await tester.startGesture(
      tester.getCenter(find.byTooltip('Focus search')),
    );
    await tester.pump();
    expect(tester.widget<TextField>(input).focusNode!.hasFocus, isTrue);
    await press.up();
    await tester.pump();
    expect(
      tester.testTextInput.log.map((call) => call.method),
      ['TextInput.show'],
    );
    await tester.tapAt(const Offset(5, 5));
    await tester.pump();
    expect(tester.widget<TextField>(input).focusNode!.hasFocus, isFalse);
    await tester.tap(find.byTooltip('Focus search'));
    await tester.pump();
    expect(tester.widget<TextField>(input).focusNode!.hasFocus, isTrue);
  });

  testWidgets('Android Back clears search with the keyboard open or closed', (
    tester,
  ) async {
    const keyboardChannel = MethodChannel('com.example.digimon_keywords_app/keyboard');
    final messenger = tester.binding.defaultBinaryMessenger;
    final startupRequests = <String>[];
    messenger.setMockMethodCallHandler(keyboardChannel, (MethodCall call) async {
      expect(tester.testTextInput.log.map((call) => call.method), contains('TextInput.setClient'));
      startupRequests.add(call.method);
    });
    addTearDown(() => messenger.setMockMethodCallHandler(keyboardChannel, null));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final input = find.byType(TextField);
    final field = tester.widget<TextField>(input);
    expect(field.focusNode!.hasFocus, isTrue);
    expect(startupRequests, ['showOnLaunch']);
    await tester.enterText(input, 'deleted');
    tester.view.viewInsets = const FakeViewPadding(bottom: 180);
    await tester.pumpAndSettle();
    expect(find.text('Blocker'), findsNothing);

    // Android handles the first Back inside the IME without popping the route.
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(field.controller!.text, isEmpty);
    expect(find.text('Blocker'), findsOneWidget);

    await tester.enterText(input, 'deleted');
    tester.view.viewInsets = const FakeViewPadding(bottom: 180);
    await tester.pump();
    await tester.tapAt(const Offset(5, 5));
    await tester.pump();
    tester.view.resetViewInsets();
    await tester.pump();
    expect(field.controller!.text, 'deleted');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(field.controller!.text, isEmpty);
    expect(find.text('Blocker'), findsOneWidget);
    expect(field.focusNode!.hasFocus, isFalse);
    expect(startupRequests, ['showOnLaunch']);
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));
}
