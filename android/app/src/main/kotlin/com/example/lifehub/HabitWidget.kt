package com.example.lifehub

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.layout.Column
import androidx.glance.layout.padding
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition

class HabitWidget : GlanceAppWidget() {
    override val stateDefinition: androidx.glance.state.GlanceStateDefinition<*>?
        get() = HomeWidgetGlanceStateDefinition()

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val prefs = currentState<HomeWidgetGlanceState>().preferences
            val text = prefs.getString("habits_text", "Sin hábitos") ?: "Sin hábitos"
            HabitWidgetContent(text)
        }
    }

    @Composable
    private fun HabitWidgetContent(text: String) {
        Column(
            modifier = GlanceModifier
                .background(Color(0xFF1E1E1E))
                .padding(12.dp)
        ) {
            Text(
                text = text,
                style = TextStyle(color = Color(0xFFFFFFFF))
            )
        }
    }
}

class HabitWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = HabitWidget()
}
