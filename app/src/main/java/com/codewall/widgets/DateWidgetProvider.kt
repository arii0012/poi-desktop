package com.codewall.widgets

import com.codewall.R

class DateWidgetProvider : Base3DWidgetProvider() {
    override val layoutId: Int = R.layout.widget_date
    override val imageViewId: Int = R.id.widget_image
    override val defaultText: String = "Mon, 1 Jan"
}
