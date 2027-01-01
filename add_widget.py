#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def w(rel, content):
    p = ROOT / rel
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(content, encoding="utf-8")
    print("escrito:", p)

def main():
    # 1. pubspec.yaml -> home_widget
    pub = ROOT / "pubspec.yaml"
    if pub.exists():
        t = pub.read_text(encoding="utf-8")
        if "home_widget:" not in t:
            t = t.replace(
                "  share_plus: ^10.0.2",
                "  share_plus: ^10.0.2" + NL + "  home_widget: ^0.7.0",
            )
            pub.write_text(t, encoding="utf-8")
            print("actualizado: pubspec.yaml (home_widget)")

    # 2. widget_service.dart (Dart)
    w("lib/modules/habits/services/widget_service.dart", NL.join([
        "import 'package:home_widget/home_widget.dart';",
        "import '../models/habit.dart';",
        "import '../models/habit_log.dart';",
        "import '../data/streak_calculator.dart';",
        "",
        "class WidgetService {",
        "  WidgetService._();",
        "  static final WidgetService instance = WidgetService._();",
        "",
        "  static const _androidName = 'HabitWidget';",
        "",
        "  Future<void> update(List<Habit> habits, Map<String, List<HabitLog>> logs) async {",
        "    final today = dayKey(DateTime.now());",
        "    final lines = <String>[];",
        "    for (final h in habits) {",
        "      if (h.archivedAt != null) continue;",
        "      final hl = logs[h.id] ?? const <HabitLog>[];",
        "      final done = hl.any((l) => l.date == today);",
        "      final stats = computeStats(h, hl);",
        "      lines.add('${done ? '✓' : '○'} ${h.name} · ${stats.current}');",
        "    }",
        "    await HomeWidget.saveWidgetData<String>('habits_text', lines.join('\\n'));",
        "    await HomeWidget.saveWidgetData<int>('habits_count', habits.length);",
        "    await HomeWidget.updateWidget(androidName: _androidName);",
        "  }",
        "}",
        "",
    ]))

    # 3. HabitWidget.kt (Glance)
    w("android/app/src/main/kotlin/com/example/lifehub/HabitWidget.kt", NL.join([
        "package com.example.lifehub",
        "",
        "import android.content.Context",
        "import androidx.compose.runtime.Composable",
        "import androidx.compose.ui.graphics.Color",
        "import androidx.compose.ui.unit.dp",
        "import androidx.glance.GlanceId",
        "import androidx.glance.GlanceModifier",
        "import androidx.glance.appwidget.GlanceAppWidget",
        "import androidx.glance.appwidget.GlanceAppWidgetReceiver",
        "import androidx.glance.appwidget.provideContent",
        "import androidx.glance.background",
        "import androidx.glance.layout.Column",
        "import androidx.glance.layout.padding",
        "import androidx.glance.text.Text",
        "import androidx.glance.text.TextStyle",
        "import es.antonborri.home_widget.HomeWidgetGlanceState",
        "import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition",
        "",
        "class HabitWidget : GlanceAppWidget() {",
        "    override val stateDefinition: androidx.glance.state.GlanceStateDefinition<*>?",
        "        get() = HomeWidgetGlanceStateDefinition()",
        "",
        "    override suspend fun provideGlance(context: Context, id: GlanceId) {",
        "        provideContent {",
        "            val prefs = currentState<HomeWidgetGlanceState>().preferences",
        "            val text = prefs.getString(\"habits_text\", \"Sin hábitos\") ?: \"Sin hábitos\"",
        "            HabitWidgetContent(text)",
        "        }",
        "    }",
        "",
        "    @Composable",
        "    private fun HabitWidgetContent(text: String) {",
        "        Column(",
        "            modifier = GlanceModifier",
        "                .background(Color(0xFF1E1E1E))",
        "                .padding(12.dp)",
        "        ) {",
        "            Text(",
        "                text = text,",
        "                style = TextStyle(color = Color(0xFFFFFFFF))",
        "            )",
        "        }",
        "    }",
        "}",
        "",
        "class HabitWidgetReceiver : GlanceAppWidgetReceiver() {",
        "    override val glanceAppWidget: GlanceAppWidget = HabitWidget()",
        "}",
        "",
    ]))

    # 4. habit_widget_info.xml
    w("android/app/src/main/res/xml/habit_widget_info.xml", NL.join([
        "<?xml version=\"1.0\" encoding=\"utf-8\"?>",
        "<appwidget-provider xmlns:android=\"http://schemas.android.com/apk/res/android\"",
        "    android:minWidth=\"180dp\"",
        "    android:minHeight=\"110dp\"",
        "    android:targetCellWidth=\"3\"",
        "    android:targetCellHeight=\"2\"",
        "    android:resizeMode=\"horizontal|vertical\"",
        "    android:widgetCategory=\"home_screen\"",
        "    android:updatePeriodMillis=\"0\" />",
        "",
    ]))

    # 5. AndroidManifest.xml -> receiver
    manifest = ROOT / "android/app/src/main/AndroidManifest.xml"
    if manifest.exists():
        t = manifest.read_text(encoding="utf-8")
        if "HabitWidgetReceiver" not in t:
            receiver = (
                "        <receiver android:name=\".HabitWidgetReceiver\"" + NL +
                "            android:exported=\"true\">" + NL +
                "            <intent-filter>" + NL +
                "                <action android:name=\"android.appwidget.action.APPWIDGET_UPDATE\" />" + NL +
                "            </intent-filter>" + NL +
                "            <meta-data" + NL +
                "                android:name=\"android.appwidget.provider\"" + NL +
                "                android:resource=\"@xml/habit_widget_info\" />" + NL +
                "        </receiver>"
            )
            t = t.replace(
                "    </application>",
                receiver + NL + "    </application>",
                1,
            )
            manifest.write_text(t, encoding="utf-8")
            print("actualizado: AndroidManifest.xml (HabitWidgetReceiver)")

    # 6. android/app/build.gradle.kts -> Glance + Compose
    gradle = ROOT / "android/app/build.gradle.kts"
    if gradle.exists():
        t = gradle.read_text(encoding="utf-8")
        if "glance-appwidget" not in t:
            t = t.replace(
                "    compileOptions {",
                "    buildFeatures {" + NL +
                "        compose = true" + NL +
                "    }" + NL +
                "    compileOptions {",
            )
            t = t.replace(
                "dependencies {",
                "dependencies {" + NL +
                '    implementation("androidx.glance:glance-appwidget:1.1.1")',
            )
            gradle.write_text(t, encoding="utf-8")
            print("actualizado: build.gradle.kts (Glance + Compose)")

    # 7. habits_page.dart -> llamar a WidgetService al marcar/desmarcar
    hp = ROOT / "lib/modules/habits/pages/habits_page.dart"
    if hp.exists():
        t = hp.read_text(encoding="utf-8")
        if "WidgetService" not in t:
            t = t.replace(
                "import '../data/streak_calculator.dart';",
                "import '../data/streak_calculator.dart';" + NL +
                "import '../services/widget_service.dart';",
            )
            # Añadir llamada tras invalidar allLogsProvider
            t = t.replace(
                "                ref.invalidate(allLogsProvider);",
                "                ref.invalidate(allLogsProvider);" + NL +
                "                final all = ref.read(allLogsProvider).asData?.value ?? {};" + NL +
                "                WidgetService.instance.update(list, all);",
            )
            hp.write_text(t, encoding="utf-8")
            print("actualizado: habits_page.dart (WidgetService)")

    print(NL + "Widget Android creado. Ahora: flutter pub get && git add . && git commit -m 'Widget Android (HabitWidget)' && git push")

if __name__ == "__main__":
    main()
