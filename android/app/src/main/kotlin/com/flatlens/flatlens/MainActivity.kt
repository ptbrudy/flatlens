package com.flatlens.flatlens

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import kotlin.concurrent.thread

/** Hands files opened from other apps to Dart (see IncomingFileService). */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pendingPath: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val reopened = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (savedInstanceState == null && !reopened) receive(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "flatlens/incoming_file")
            .apply {
                setMethodCallHandler { call, result ->
                    if (call.method == "take") {
                        result.success(pendingPath)
                        pendingPath = null
                    } else {
                        result.notImplemented()
                    }
                }
            }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        receive(intent)
    }

    private fun receive(intent: Intent) {
        val uri = when (intent.action) {
            Intent.ACTION_VIEW -> intent.data
            Intent.ACTION_SEND -> sharedUri(intent)
            else -> null
        } ?: return
        // Only content shared by another app, never a path inside this one.
        if (uri.scheme != "content") return

        thread {
            val copied = try {
                copyToCache(uri)
            } catch (_: IOException) {
                null
            } catch (_: SecurityException) {
                null
            }
            runOnUiThread {
                pendingPath = copied
                channel?.invokeMethod(if (copied == null) "failed" else "ready", null)
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun sharedUri(intent: Intent): Uri? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            intent.getParcelableExtra(Intent.EXTRA_STREAM)
        }

    private fun copyToCache(uri: Uri): String? {
        val target = File.createTempFile("incoming", ".flatlens", cacheDir)
        val input = contentResolver.openInputStream(uri) ?: return null
        input.use { source -> target.outputStream().use { source.copyTo(it) } }
        return target.path
    }
}
