#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    p = ROOT / "android/app/src/main/kotlin/com/example/lifehub/HabitWidget.kt"
    if not p.exists():
        print("ERROR: no existe HabitWidget.kt")
        return

    content = NL.join([
        "package com.example.lifehub",
        "",
        "import android.content.Context",
        "import androidx.compose.runtime.Composable",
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
        "    override val stateDefinition = HomeWidgetGlanceStateDefinition()",
        "",
        "    override suspend fun provideGlance(context: Context, id: GlanceId) {",
        "        provideContent {",
        "            val state = currentState<HomeWidgetGlanceState>()",
        "            val prefs = state.preferences",
        "            val text = prefs.getString(\"habits_text\", \"Sin hábitos\") ?: \"Sin hábitos\"",
        "            HabitWidgetContent(text)",
        "        }",
        "    }",
        "",
        "    @Composable",
        "    private fun HabitWidgetContent(text: String) {",
        "        Column(",
        "            modifier = GlanceModifier",
        "                .background(ColorProvider(0xFF1E1E1E))",
        "                .padding(12.dp)",
        "        ) {",
        "            Text(",
        "                text = text,",
        "                style = TextStyle(color = ColorProvider(0xFFFFFFFF))",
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
    print("actualizado: HabitWidget.kt (imports correctos + ColorProvider + receiver)")

    # Asegurar que el manifest apunta al receiver correcto
    manifest = ROOT / "android/app/src/main/AndroidManifest.xml"
    if manifest.exists():
        t = manifest.read_text(encoding="utf-8")
        if "HabitWidgetReceiver" in t and ".HabitWidgetReceiver" not in t:
            t = t.replace("HabitWidgetReceiver", ".HabitWidgetReceiver")
            manifest.write_text(t, encoding="utf-8")
            print("actualizado: AndroidManifest.xml (receiver con punto)")
        else:
            print("sin cambios: AndroidManifest.xml")

    print(NL + "Listo. Ahora: git add . && git commit -m 'Fix: HabitWidget imports y receiver' && git push")

if __name__ == "__main__":
    main()
