package com.kainuwa.dualspace

import android.content.Intent
import com.kainuwa.dualspace.bridge.EngineBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private lateinit var bridge: EngineBridge

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        bridge = EngineBridge(this)
        bridge.register(flutterEngine.dartExecutor.binaryMessenger)
    }

    @Suppress("DEPRECATION", "OVERRIDE_DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == EngineBridge.REQUEST_PICK_APK) {
            bridge.onApkPicked(if (resultCode == RESULT_OK) data?.data else null)
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }
}
