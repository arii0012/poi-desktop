package com.codewall.widgets

import com.codewall.R

class ClockWidgetProvider : Base3DWidgetProvider() {
    override val layoutId: Int = R.layout.widget_clock
    override val imageViewId: Int = R.id.widget_image
    override val defaultText: String = "12:00"
}
