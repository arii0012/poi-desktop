package com.codewall

import android.app.Activity
import android.app.WallpaperManager
import android.content.ComponentName
import android.content.Intent
import android.os.Bundle
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import com.codewall.wallpaper.CustomWallpaperService

class MainActivity : Activity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(48, 48, 48, 48)
        }

        val title = TextView(this).apply {
            text = "CodeWall 3D Native"
            textSize = 24f
            setPadding(0, 0, 0, 32)
        }

        val btnSet = Button(this).apply {
            text = "Set as Live Wallpaper"
            setOnClickListener {
                val intent = Intent(WallpaperManager.ACTION_CHANGE_LIVE_WALLPAPER).apply {
                    putExtra(
                        WallpaperManager.EXTRA_LIVE_WALLPAPER_COMPONENT,
                        ComponentName(this@MainActivity, CustomWallpaperService::class.java)
                    )
                }
                startActivity(intent)
            }
        }

        layout.addView(title)
        layout.addView(btnSet)
        setContentView(layout)
    }
}
