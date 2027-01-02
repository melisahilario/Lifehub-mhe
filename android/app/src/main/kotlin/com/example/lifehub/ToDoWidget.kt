package com.example.lifehub

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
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

class ToDoWidget : GlanceAppWidget() {
    override val stateDefinition = HomeWidgetGlanceStateDefinition()

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val state = currentState<HomeWidgetGlanceState>()
            val prefs = state.preferences
            val text = prefs.getString("todos_text", "Sin tareas") ?: "Sin tareas"
            ToDoContent(text)
        }
    }

    @Composable
    private fun ToDoContent(text: String) {
        Column(
            modifier = GlanceModifier
                .background(Color(0xFF1E1E1E))
                .padding(12.dp)
        ) {
            Text(
                text = text,
                style = TextStyle(color = ColorProvider(Color(0xFFFFFFFF)))
            )
        }
    }
}

class ToDoWidgetReceiver : HomeWidgetGlanceWidgetReceiver<ToDoWidget>() {
    override val glanceAppWidget = ToDoWidget()
}
