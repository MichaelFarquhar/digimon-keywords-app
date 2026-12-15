import 'dart:async';
import 'dart:convert';
import 'dart:ui' show FlutterView;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Digimon Keywords',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff36d9f4), brightness: Brightness.dark),
      scaffoldBackgroundColor: const Color(0xff07111f),
      fontFamily: 'Bahnschrift',
      fontFamilyFallback: const ['Arial', 'sans-serif'],
      useMaterial3: true,
    ),
    home: const KeywordScreen(),
  );
}

class Keyword {
  const Keyword(this.name, this.description);
  final String name;
  final String description;
}

class KeywordScreen extends StatefulWidget {
  const KeywordScreen({super.key});
  @override
  State<KeywordScreen> createState() => _KeywordScreenState();
}

class _KeywordScreenState extends State<KeywordScreen> with WidgetsBindingObserver {
  static const _androidKeyboard = MethodChannel(
    'com.example.digimon_keywords_app/keyboard',
  );
  final _controller = TextEditingController();
  final _focus = FocusNode();
  late final Future<List<Keyword>> _keywords = _loadKeywords();
  FlutterView? _view;
  bool _keyboardWasVisible = false;

  bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    if (_isAndroid) {
      WidgetsBinding.instance.addObserver(this);
      _focus.addListener(_showKeyboardOnInitialFocus);
    }
  }

  void _showKeyboardOnInitialFocus() {
    if (!_focus.hasFocus) return;
    _focus.removeListener(_showKeyboardOnInitialFocus);
    // Let EditableText register its input client before asking Android to show it.
    scheduleMicrotask(() {
      if (mounted && _focus.hasFocus && !_keyboardWasVisible) {
        _androidKeyboard.invokeMethod<void>('showOnLaunch');
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final view = View.of(context);
    _view = view;
    _keyboardWasVisible = view.viewInsets.bottom > 0;
  }

  @override
  void didChangeMetrics() {
    final wasVisible = _keyboardWasVisible;
    _keyboardWasVisible = (_view?.viewInsets.bottom ?? 0) > 0;
    // Android can consume Back to hide the IME while the field keeps focus.
    if (wasVisible &&
        !_keyboardWasVisible &&
        _focus.hasFocus &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      _clearSearch();
    }
  }

  void _clearSearch() {
    if (_controller.text.isEmpty) return;
    _controller.clear();
    setState(() {});
  }

  void _showSearchKeyboard() {
    if (_focus.hasFocus) {
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    } else {
      _focus.requestFocus();
    }
  }

  Future<List<Keyword>> _loadKeywords() async {
    final data = jsonDecode(await rootBundle.loadString('assets/data/keyword_effects.json')) as Map<String, dynamic>;
    return (data['keywords'] as List<dynamic>).map((item) {
      final entry = item as Map<String, dynamic>;
      return Keyword(entry['name'] as String, entry['description'] as String);
    }).toList();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !_isAndroid || _controller.text.isEmpty,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _isAndroid) _clearSearch();
    },
    child: _buildScaffold(),
  );

  Widget _buildScaffold() => Scaffold(
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xff132536),
            border: Border(bottom: BorderSide(color: Color(0xff345065))),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: _buildSearchField(),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: FutureBuilder<List<Keyword>>(
                  future: _keywords,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(child: Text('Unable to load keyword effects.'));
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final query = _controller.text.trim().toLowerCase();
                    final matches = snapshot.data!.where((entry) {
                      return entry.name.toLowerCase().contains(query) ||
                          entry.description.toLowerCase().contains(query);
                    }).toList();
                    if (matches.isEmpty) {
                      return const Center(
                        child: Text(
                          'No matching effects found.',
                          style: TextStyle(color: Color(0xff91aab9)),
                        ),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 88),
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: matches.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => _KeywordCard(keyword: matches[index]),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    floatingActionButton: TextFieldTapRegion(
      child: FloatingActionButton(
        tooltip: 'Focus search',
        backgroundColor: const Color(0xff23516a),
        foregroundColor: const Color(0xffb4f3ff),
        elevation: 8,
        shape: const CircleBorder(),
        onPressed: _showSearchKeyboard,
        child: const Icon(Icons.search_rounded, size: 26),
      ),
    ),
  );

  Widget _buildSearchField() => TextField(
    controller: _controller,
    focusNode: _focus,
    autofocus: true,
    onChanged: (_) => setState(() {}),
    onTapOutside: (_) => _focus.unfocus(),
    style: const TextStyle(color: Colors.white, fontSize: 16, letterSpacing: .3),
    decoration: InputDecoration(
      hintText: 'Search keywords or effects',
      hintStyle: const TextStyle(color: Color(0xff9ab6c4), letterSpacing: .3),
      prefixIcon: const Padding(
        padding: EdgeInsets.only(left: 16, right: 12),
        child: Icon(Icons.search_rounded, color: Color(0xff53dff4), size: 26),
      ),
      suffixIcon: _controller.text.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _clearSearch();
                  _focus.requestFocus();
                },
                icon: const Icon(Icons.close_rounded, color: Color(0xff9ab6c4)),
              ),
            ),
      filled: true,
      fillColor: const Color(0xff0b1926),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xff345065)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xff40d7ef), width: 1.5),
      ),
    ),
  );
}

class _KeywordCard extends StatelessWidget {
  const _KeywordCard({required this.keyword});
  final Keyword keyword;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(17, 16, 17, 17),
    decoration: BoxDecoration(
      color: const Color(0xff0e2030),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xff203e50)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xffd75e25), Color(0xff8f2d10)]),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xffffad62), width: 1.3),
          boxShadow: const [BoxShadow(color: Color(0xff401a10), offset: Offset(0, 2), blurRadius: 0)],
        ),
        child: Text(keyword.name, style: const TextStyle(color: Color(0xfffff1dc), fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: .3, shadows: [Shadow(color: Color(0xff65200c), offset: Offset(0, 1), blurRadius: 2)])),
      ),
      const SizedBox(height: 11),
      Text(keyword.description, style: const TextStyle(color: Color(0xffc2d3dc), fontSize: 14, height: 1.5)),
    ]),
  );
}
