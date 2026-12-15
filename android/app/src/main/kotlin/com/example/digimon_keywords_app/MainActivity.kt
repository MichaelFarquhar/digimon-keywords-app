package com.example.digimon_keywords_app

import androidx.core.view.ViewCompat
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var keyboardChannel: MethodChannel? = null
    private var startupKeyboardPending = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        keyboardChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.digimon_keywords_app/keyboard",
        ).apply {
            setMethodCallHandler { call, result ->
                if (call.method == "showOnLaunch") {
                    startupKeyboardPending = true
                    showStartupKeyboardIfReady()
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) showStartupKeyboardIfReady()
    }

    private fun showStartupKeyboardIfReady() {
        if (!startupKeyboardPending || !hasWindowFocus()) return
        val flutterView = findViewById<FlutterView>(FLUTTER_VIEW_ID) ?: return
        flutterView.post {
            if (!startupKeyboardPending || !flutterView.hasWindowFocus() || isFinishing) {
                return@post
            }
            startupKeyboardPending = false
            val ime = WindowInsetsCompat.Type.ime()
            if (ViewCompat.getRootWindowInsets(flutterView)?.isVisible(ime) != true) {
                flutterView.requestFocus()
                WindowCompat.getInsetsController(window, flutterView).show(ime)
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        startupKeyboardPending = false
        keyboardChannel?.setMethodCallHandler(null)
        keyboardChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
