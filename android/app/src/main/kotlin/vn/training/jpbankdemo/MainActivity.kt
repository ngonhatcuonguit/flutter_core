package vn.training.jpbankdemo

import android.content.Intent
import android.util.AtomicFile
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "training/share").setMethodCallHandler { call, result ->
            val name = call.arguments as? String
            if (call.method != "present" || name == null) {
                result.notImplemented()
            } else {
                val share = Intent(Intent.ACTION_SEND).apply {
                    type = "text/plain"
                    putExtra(Intent.EXTRA_TEXT, name)
                }
                try {
                    startActivity(Intent.createChooser(share, null))
                    result.success(null)
                } catch (_: android.content.ActivityNotFoundException) {
                    result.error("unavailable", null, null)
                }
            }
        }
        val file = AtomicFile(File(noBackupFilesDir, "training-v1.json"))
        MethodChannel(messenger, "training/scenario", io.flutter.plugin.common.StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue()).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "read" -> result.success(try {
                        String(file.readFully(), Charsets.UTF_8)
                    } catch (missing: java.io.FileNotFoundException) {
                        if (file.baseFile.exists()) throw missing
                        null
                    })
                    "write" -> {
                        val bytes = (call.arguments as String).toByteArray(Charsets.UTF_8)
                        val stream = file.startWrite()
                        try {
                            stream.write(bytes)
                            file.finishWrite(stream)
                        } catch (error: Exception) {
                            file.failWrite(stream)
                            throw error
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (_: Exception) {
                result.error("storage", "Cannot access the local scenario.", null)
            }
        }
    }
}
