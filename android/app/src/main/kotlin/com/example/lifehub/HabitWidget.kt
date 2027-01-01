package com.example.lifehub

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Column
import androidx.glance.layout.padding
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver

class HabitWidget : GlanceAppWidget() {
    override val stateDefinition = HomeWidgetGlanceStateDefinition()

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val state = currentState<HomeWidgetGlanceState>()
            val prefs = state.preferences
            val text = prefs.getString("habits_text", "Sin hábitos") ?: "Sin hábitos"
            HabitWidgetContent(text)
        }
    }

    @Composable
    private fun HabitWidgetContent(text: String) {
        Column(
            modifier = GlanceModifier
                .background(ColorProvider(0xFF1E1E1E))
                .padding(12.dp)
        ) {
            Text(
                text = text,
                style = TextStyle(color = ColorProvider(0xFFFFFFFF))
            )
        }
    }
}

class HabitWidgetReceiver : HomeWidgetGlanceWidgetReceiver<HabitWidget>() {
    override val glanceAppWidget = HabitWidget()
}
