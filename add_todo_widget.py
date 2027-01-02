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
    # 1. ToDoWidget.kt
    w("android/app/src/main/kotlin/com/example/lifehub/ToDoWidget.kt", NL.join([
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
        "class ToDoWidget : GlanceAppWidget() {",
        "    override val stateDefinition = HomeWidgetGlanceStateDefinition()",
        "",
        "    override suspend fun provideGlance(context: Context, id: GlanceId) {",
        "        provideContent {",
        "            val state = currentState<HomeWidgetGlanceState>()",
        "            val prefs = state.preferences",
        "            val text = prefs.getString(\"todos_text\", \"Sin tareas\") ?: \"Sin tareas\"",
        "            ToDoContent(text)",
        "        }",
        "    }",
        "",
        "    @Composable",
        "    private fun ToDoContent(text: String) {",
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
        "class ToDoWidgetReceiver : HomeWidgetGlanceWidgetReceiver<ToDoWidget>() {",
        "    override val glanceAppWidget = ToDoWidget()",
        "}",
        "",
    ]))

    # 2. todo_widget_info.xml
    w("android/app/src/main/res/xml/todo_widget_info.xml", NL.join([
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

    # 3. AndroidManifest.xml -> receiver ToDoWidget
    manifest = ROOT / "android/app/src/main/AndroidManifest.xml"
    if manifest.exists():
        t = manifest.read_text(encoding="utf-8")
        if "ToDoWidgetReceiver" not in t:
            receiver = (
                "        <receiver android:name=\".ToDoWidgetReceiver\"" + NL +
                "            android:exported=\"true\">" + NL +
                "            <intent-filter>" + NL +
                "                <action android:name=\"android.appwidget.action.APPWIDGET_UPDATE\" />" + NL +
                "            </intent-filter>" + NL +
                "            <meta-data" + NL +
                "                android:name=\"android.appwidget.provider\"" + NL +
                "                android:resource=\"@xml/todo_widget_info\" />" + NL +
                "        </receiver>"
            )
            t = t.replace("    </application>", receiver + NL + "    </application>", 1)
            manifest.write_text(t, encoding="utf-8")
            print("actualizado: AndroidManifest.xml (ToDoWidgetReceiver)")

    # 4. widget_service.dart -> añadir update de to-dos
    p = ROOT / "lib/modules/habits/services/widget_service.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "todos_text" not in t:
            t = t.replace(
                "import '../models/habit.dart';",
                "import '../models/habit.dart';" + NL +
                "import '../models/todo.dart';",
            )
            t = t.replace(
                "  static const _androidName = 'HabitWidget';",
                "  static const _androidName = 'HabitWidget';" + NL +
                "  static const _androidTodoName = 'ToDoWidget';",
            )
            t = t.replace(
                "    await HomeWidget.updateWidget(androidName: _androidName);",
                "    await HomeWidget.updateWidget(androidName: _androidName);",
            )
            t = t.rstrip()
            # añadir método updateTodos antes del cierre de clase
            t = t.replace(
                "}",
                NL +
                "  Future<void> updateTodos(List<Todo> todos) async {" + NL +
                "    final pending = todos.where((t) => !t.done).toList();" + NL +
                "    final lines = pending.map((t) => '○ ${t.title}').join('\\n');" + NL +
                "    await HomeWidget.saveWidgetData<String>('todos_text'," + NL +
                "        lines.isEmpty ? 'Sin tareas' : lines);" + NL +
                "    await HomeWidget.updateWidget(androidName: _androidTodoName);" + NL +
                "  }" + NL +
                "}" + NL,
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: widget_service.dart (updateTodos)")

    # 5. todos_page.dart -> actualizar widget al cambiar
    p = ROOT / "lib/modules/habits/pages/todos_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "WidgetService" not in t:
            t = t.replace(
                "import '../providers/todo_provider.dart';",
                "import '../providers/todo_provider.dart';" + NL +
                "import '../services/widget_service.dart';",
            )
            t = t.replace(
                "            ref.invalidate(todosProvider);",
                "            ref.invalidate(todosProvider);" + NL +
                "            final todos = ref.read(todosProvider).asData?.value ?? [];" + NL +
                "            WidgetService.instance.updateTodos(todos);",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: todos_page.dart (widget update)")

    # 6. habit.dart -> campo todoLink
    p = ROOT / "lib/modules/habits/models/habit.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "todoLink" not in t:
            t = t.replace(
                "    this.substeps = const [],",
                "    this.substeps = const []," + NL +
                "    this.todoLink = '',",
            )
            t = t.replace(
                "  final List<String> substeps;",
                "  final List<String> substeps;" + NL +
                "  final String todoLink;",
            )
            t = t.replace(
                "    'substeps': substeps.join('|'),",
                "    'substeps': substeps.join('|')," + NL +
                "    'todoLink': todoLink,",
            )
            t = t.replace(
                "    substeps: _parseStringList(m['substeps']),",
                "    substeps: _parseStringList(m['substeps'])," + NL +
                "    todoLink: (m['todoLink'] ?? '') as String,",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habit.dart (todoLink)")

    # 7. app_database.dart -> columna todoLink + version 10
    p = ROOT / "lib/core/db/app_database.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "todoLink" not in t:
            t = t.replace(
                "            substeps TEXT NOT NULL DEFAULT '',",
                "            substeps TEXT NOT NULL DEFAULT ''," + NL +
                "            todoLink TEXT NOT NULL DEFAULT '',",
            )
            t = t.replace("version: 9,", "version: 10,")
            if "oldVersion < 10" not in t:
                t = t.replace(
                    "        if (oldVersion < 9) {" + NL +
                    "          await db.execute('''" + NL +
                    "            CREATE TABLE categories (" + NL +
                    "              id INTEGER PRIMARY KEY AUTOINCREMENT," + NL +
                    "              name TEXT NOT NULL," + NL +
                    "              color INTEGER NOT NULL" + NL +
                    "            )" + NL +
                    "          ''');" + NL +
                    "        }",
                    "        if (oldVersion < 9) {" + NL +
                    "          await db.execute('''" + NL +
                    "            CREATE TABLE categories (" + NL +
                    "              id INTEGER PRIMARY KEY AUTOINCREMENT," + NL +
                    "              name TEXT NOT NULL," + NL +
                    "              color INTEGER NOT NULL" + NL +
                    "            )" + NL +
                    "          ''');" + NL +
                    "        }" + NL +
                    "        if (oldVersion < 10) {" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN todoLink TEXT NOT NULL DEFAULT ''\");" + NL +
                    "        }",
                )
            p.write_text(t, encoding="utf-8")
            print("actualizado: app_database.dart (todoLink + version 10)")

    # 8. habits_page.dart -> drag-to-reorder + hábito que cuenta to-dos
    p = ROOT / "lib/modules/habits/pages/habits_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "ReorderableListView" not in t:
            # Reemplazar ListView.builder por ReorderableListView.builder
            old_list = (
                "          return ListView.builder(" + NL +
                "            padding: const EdgeInsets.all(16)," + NL +
                "            itemCount: list.length," + NL +
                "            itemBuilder: (_, i) {"
            )
            new_list = (
                "          return ReorderableListView.builder(" + NL +
                "            padding: const EdgeInsets.all(16)," + NL +
                "            itemCount: list.length," + NL +
                "            onReorder: (oldIndex, newIndex) async {" + NL +
                "              if (newIndex > oldIndex) newIndex -= 1;" + NL +
                "              final moved = list.removeAt(oldIndex);" + NL +
                "              list.insert(newIndex, moved);" + NL +
                "              final repo = ref.read(habitRepositoryProvider);" + NL +
                "              for (var i = 0; i < list.length; i++) {" + NL +
                "                final h = list[i];" + NL +
                "                await repo.upsertHabit(Habit(" + NL +
                "                  id: h.id, name: h.name, icon: h.icon," + NL +
                "                  category: h.category, description: h.description," + NL +
                "                  color: h.color, sortOrder: i," + NL +
                "                  perDayTarget: h.perDayTarget, interval: h.interval," + NL +
                "                  targetFrequency: h.targetFrequency," + NL +
                "                  scheduleWeekdays: h.scheduleWeekdays," + NL +
                "                  scheduleEvery: h.scheduleEvery," + NL +
                "                  scheduleUnit: h.scheduleUnit, kind: h.kind," + NL +
                "                  unitLabel: h.unitLabel, incrementAmount: h.incrementAmount," + NL +
                "                  quantKind: h.quantKind, createdAt: h.createdAt," + NL +
                "                  archivedAt: h.archivedAt, restDays: h.restDays," + NL +
                "                  reminderHour: h.reminderHour, reminderMinute: h.reminderMinute," + NL +
                "                  substeps: h.substeps, vacationStart: h.vacationStart," + NL +
                "                  vacationEnd: h.vacationEnd, keepReminding: h.keepReminding," + NL +
                "                  reminderWeekdays: h.reminderWeekdays," + NL +
                "                  todoLink: h.todoLink," + NL +
                "                ));" + NL +
                "              }" + NL +
                "              ref.invalidate(habitsProvider);" + NL +
                "            }," + NL +
                "            itemBuilder: (_, i) {"
            )
            t = t.replace(old_list, new_list)
            # Añadir key a cada Padding para ReorderableListView
            t = t.replace(
                "              return Padding(" + NL +
                "                padding: const EdgeInsets.only(bottom: 12)," + NL +
                "                child: card," + NL +
                "              );",
                "              return Padding(" + NL +
                "                key: ValueKey(h.id)," + NL +
                "                padding: const EdgeInsets.only(bottom: 12)," + NL +
                "                child: card," + NL +
                "              );",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habits_page.dart (drag-to-reorder)")

    # 9. habit_form_page.dart -> campo todoLink
    p = ROOT / "lib/modules/habits/pages/habit_form_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "todoLink" not in t:
            t = t.replace(
                "  bool _archived = false;",
                "  bool _archived = false;" + NL +
                "  String _todoLink = '';",
            )
            t = t.replace(
                "      _archived = h.archivedAt != null;",
                "      _archived = h.archivedAt != null;" + NL +
                "      _todoLink = h.todoLink;",
            )
            t = t.replace(
                "        archivedAt: _archived",
                "        todoLink: _todoLink," + NL +
                "        archivedAt: _archived",
            )
            t = t.replace(
                "            const SizedBox(height: 16)," + NL +
                "            SwitchListTile(" + NL +
                "              title: const Text('Archivado'),",
                "            const SizedBox(height: 16)," + NL +
                "            const Text('Proyecto de to-dos vinculado'," + NL +
                "                style: TextStyle(fontWeight: FontWeight.w700))," + NL +
                "            const SizedBox(height: 8)," + NL +
                "            TextField(" + NL +
                "              controller: TextEditingController(text: _todoLink)," + NL +
                "              decoration: const InputDecoration(" + NL +
                "                labelText: 'Nombre del proyecto (vacío = ninguno)'," + NL +
                "                border: OutlineInputBorder()," + NL +
                "              )," + NL +
                "              onChanged: (v) => _todoLink = v.trim()," + NL +
                "            )," + NL +
                "            const SizedBox(height: 16)," + NL +
                "            SwitchListTile(" + NL +
                "              title: const Text('Archivado'),",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habit_form_page.dart (todoLink)")

    print(NL + "Widget ToDoWidget + hábito que cuenta to-dos + drag-to-reorder.")
    print("Nota: el hábito que cuenta to-dos requiere lógica de conteo (siguiente iteración).")

if __name__ == "__main__":
    main()

