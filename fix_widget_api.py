#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 1. pubspec.yaml -> actualizar home_widget a ^0.9.0
    pub = ROOT / "pubspec.yaml"
    if pub.exists():
        t = pub.read_text(encoding="utf-8")
        t = t.replace("home_widget: ^0.7.0", "home_widget: ^0.9.0")
        pub.write_text(t, encoding="utf-8")
        print("actualizado: pubspec.yaml (home_widget ^0.9.0)")

    # 2. HabitWidget.kt con API correcta
    p = ROOT / "android/app/src/main/kotlin/com/example/lifehub/HabitWidget.kt"
    if p.exists():
        content = NL.join([
            "package com.example.lifehub",
            "",
            "import android.content.Context",
            "import androidx.compose.runtime.Composable",
            "import androidx.compose.ui.graphics.Color",
            "import androidx.compose.ui.unit.dp",
            "import androidx.glance.GlanceId",
            "import androidx.glance.GlanceModifier",
            "import androidx.glance.appwidget.GlanceAppWidget",
            "import androidx.glance.appwidget.provideContent",
            "import androidx.glance.background",
            "import androidx.glance.currentState",
            "import androidx.glance.layout.Column",
            "import androidx.glance.layout.padding",
            "import androidx.glance.text.Text",
            "import androidx.glance.text.TextStyle",
            "import androidx.glance.unit.ColorProvider",
            "import es.antonborri.home_widget.HomeWidgetGlanceState",
            "import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition",
            "import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver",
            "",
            "class HabitWidget : GlanceAppWidget() {",
            "    override val stateDefinition: GlanceStateDefinition<*>?",
            "        get() = HomeWidgetGlanceStateDefinition()",
            "",
            "    override suspend fun provideGlance(context: Context, id: GlanceId) {",
            "        provideContent {",
            "            GlanceContent(context, currentState())",
            "        }",
            "    }",
            "",
            "    @Composable",
            "    private fun GlanceContent(context: Context, currentState: HomeWidgetGlanceState) {",
            "        val prefs = currentState.preferences",
            "        val text = prefs.getString(\"habits_text\", \"Sin hábitos\") ?: \"Sin hábitos\"",
            "        Column(",
            "            modifier = GlanceModifier",
            "                .background(Color(0xFF1E1E1E))",
            "                .padding(12.dp)",
            "        ) {",
            "            Text(",
            "                text = text,",
            "                style = TextStyle(color = ColorProvider(Color(0xFFFFFFFF)))",
            "            )",
            "        }",
            "    }",
            "}",
            "",
            "class HabitWidgetReceiver : HomeWidgetGlanceWidgetReceiver<HabitWidget>() {",
            "    override val glanceAppWidget = HabitWidget()",
            "}",
            "",
        ])
        p.write_text(content, encoding="utf-8")
        print("actualizado: HabitWidget.kt (API correcta + ColorProvider + dp)")

    print(NL + "Listo. Ahora: flutter pub get && git add . && git commit -m 'Fix: home_widget 0.9.0 + API Glance correcta' && git push")

if __name__ == "__main__":
    main()
