package com.qrsh.qrsh

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val deviceKey = DeviceKeyChannel()
    private val backupFolder by lazy { BackupFolderChannel(this) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, DeviceKeyChannel.CHANNEL)
            .setMethodCallHandler { call, result -> deviceKey.handle(call, result) }
        MethodChannel(messenger, BackupFolderChannel.CHANNEL)
            .setMethodCallHandler { call, result -> backupFolder.handle(call, result) }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (backupFolder.onActivityResult(requestCode, resultCode, data)) return
        super.onActivityResult(requestCode, resultCode, data)
    }
}
