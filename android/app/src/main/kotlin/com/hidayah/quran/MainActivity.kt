package com.hidayah.quran

import android.hardware.GeomagneticField
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity is required by local_auth (privacy lock).
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Android compass headings are relative to magnetic north. The Qibla
        // bearing is relative to true north, so the app asks Android's World
        // Magnetic Model for the local declination and corrects the heading.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hidayah/geomagnetic")
            .setMethodCallHandler { call, result ->
                if (call.method == "declination") {
                    val lat = call.argument<Double>("latitude")
                    val lng = call.argument<Double>("longitude")
                    if (lat == null || lng == null) {
                        result.error("ARGS", "latitude and longitude are required", null)
                    } else {
                        val field = GeomagneticField(lat.toFloat(), lng.toFloat(), 0f, System.currentTimeMillis())
                        result.success(field.declination.toDouble())
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
