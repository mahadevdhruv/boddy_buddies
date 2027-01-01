package com.dhruvapps.kidslearning

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * The app's only platform code: it lets the grown-ups area save a finished
 * worksheet as a PDF through Android's own file picker.
 *
 * `ACTION_CREATE_DOCUMENT` needs no permission and no network. The bytes are
 * held here only while the picker is open, and every outcome is reported back
 * so Dart can stay quiet on a cancel and explain a real failure.
 */
class MainActivity : FlutterActivity() {
    private var pendingBytes: ByteArray? = null
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "savePdf" -> startSave(call.argument<ByteArray>("bytes"), call.argument<String>("name"), result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun startSave(bytes: ByteArray?, name: String?, result: MethodChannel.Result) {
        if (bytes == null || bytes.isEmpty()) {
            result.error("no_bytes", "The PDF was empty.", null)
            return
        }
        if (pendingResult != null) {
            result.error("busy", "A save is already open.", null)
            return
        }
        pendingBytes = bytes
        pendingResult = result
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "application/pdf"
            putExtra(Intent.EXTRA_TITLE, name ?: "milo.pdf")
        }
        try {
            startActivityForResult(intent, REQUEST_SAVE_PDF)
        } catch (error: Exception) {
            pendingBytes = null
            pendingResult = null
            result.error("no_picker", error.message, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != REQUEST_SAVE_PDF) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val bytes = pendingBytes
        val result = pendingResult
        pendingBytes = null
        pendingResult = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null || bytes == null) {
            result?.success(null)
            return
        }
        try {
            contentResolver.openOutputStream(uri)?.use { it.write(bytes) }
            result?.success(uri.lastPathSegment ?: "")
        } catch (error: Exception) {
            result?.error("write_failed", error.message, null)
        }
    }

    companion object {
        private const val CHANNEL = "milo/pdf"
        private const val REQUEST_SAVE_PDF = 4242
    }
}
