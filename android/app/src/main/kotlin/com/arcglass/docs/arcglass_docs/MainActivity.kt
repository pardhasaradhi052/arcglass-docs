package com.arcglass.docs.arcglass_docs

import android.os.Build
import android.os.Bundle
import android.view.Display
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Optimize for Poco F5 & high-refresh OLED displays (request 120Hz mode)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.attributes = window.attributes.apply {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
                val highestMode: Display.Mode? = display?.supportedModes
                    ?.maxByOrNull { it.refreshRate }
                if (highestMode != null) {
                    preferredDisplayModeId = highestMode.modeId
                }
            }
        }
    }
}
