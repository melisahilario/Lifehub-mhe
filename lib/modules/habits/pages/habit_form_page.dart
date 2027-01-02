import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/habit.dart';
import '../providers.dart';
import '../services/reminder_service.dart';

const _palette = <int>[
  0xFF2196F3, 0xFF4CAF50, 0xFFF44336, 0xFFFF9800,
  0xFF9C27B0, 0xFF00BCD4, 0xFF795548, 0xFF607D8B,
];

const _icons = <String>[
  'target', 'water', 'book', 'run', 'sleep', 'food',
  'heart', 'star', 'sun', 'moon', 'music', 'code',
];

class HabitFormPage extends ConsumerStatefulWidget {
  const HabitFormPage({super.key, this.existing});
  final Habit? existing;

  @override
  ConsumerState<HabitFormPage> createState() => _HabitFormPageState();
}

class _HabitFormPageState extends ConsumerState<HabitFormPage> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();
  final _substepCtrl = TextEditingController();

  int _color = _palette.first;
  String _icon = 'target';
  int _kind = 0;
  int _interval = 0;
  int _targetFrequency = 1;
  final Set<int> _weekdays = {};
  int _scheduleEvery = 2;
  int _scheduleUnit = 0;
  final Set<int> _restDays = {};
  int? _reminderHour;
  bool _keepReminding = false;
  final Set<int> _reminderWeekdays = {};
  int? _reminderMinute;
  final List<String> _substeps = [];
  bool _saving = false;
  DateTime? _vacationStart;
  DateTime? _vacationEnd;
  bool _archived = false;
  String _todoLink = '';
  String _coverPath = '';
  String _customIcon = '';
  bool _iconIsImage = false;
  bool _fromLastDone = false;

  @override
  void initState() {
    super.initState();
    final h = widget.existing;
    if (h != null) {
      _nameCtrl.text = h.name;
      _descCtrl.text = h.description;
      _targetCtrl.text = h.perDayTarget.toString();
      _unitCtrl.text = h.unitLabel;
      _color = h.color;
      _icon = h.icon;
      _kind = h.kind;
      _interval = h.interval;
      _targetFrequency = h.targetFrequency;
      _weekdays.addAll(h.scheduleWeekdays);
      _scheduleEvery = h.scheduleEvery;
      _scheduleUnit = h.scheduleUnit;
      _restDays.addAll(h.restDays);
      _reminderHour = h.reminderHour;
      _reminderMinute = h.reminderMinute;
      _keepReminding = h.keepReminding;
      _reminderWeekdays.addAll(h.reminderWeekdays);
      _substeps.addAll(h.substeps);
      if (h.vacationStart != null) {
        _vacationStart = DateTime.tryParse(h.vacationStart!);
      }
      if (h.vacationEnd != null) {
        _vacationEnd = DateTime.tryParse(h.vacationEnd!);
      }
      _archived = h.archivedAt != null;
      _todoLink = h.todoLink;
      _coverPath = h.coverPath;
      _customIcon = h.customIcon;
      _iconIsImage = h.iconIsImage;
      _fromLastDone = h.fromLastDone;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _targetCtrl.dispose();
    _unitCtrl.dispose();
    _substepCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _reminderHour ?? 9,
        minute: _reminderMinute ?? 0,
      ),
    );
    if (t != null) {
      setState(() {
        _reminderHour = t.hour;
        _reminderMinute = t.minute;
      });
    }
  }

  Future<void> _pickVacation() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: _vacationStart != null && _vacationEnd != null
          ? DateTimeRange(start: _vacationStart!, end: _vacationEnd!)
          : null,
    );
    if (range != null) {
      setState(() {
        _vacationStart = range.start;
        _vacationEnd = range.end;
      });
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(habitRepositoryProvider);
      final id = widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString();
      final h = Habit(
        id: id,
        name: name,
        icon: _icon,
        description: _descCtrl.text.trim(),
        color: _color,
        perDayTarget: double.tryParse(_targetCtrl.text) ?? 1,
        interval: _interval,
        targetFrequency: _targetFrequency,
        scheduleWeekdays: _weekdays.toList()..sort(),
        scheduleEvery: _scheduleEvery,
        scheduleUnit: _scheduleUnit,
        kind: _kind,
        unitLabel: _unitCtrl.text.trim(),
        createdAt: widget.existing?.createdAt ??
            DateTime.now().toIso8601String(),
        restDays: _restDays.toList()..sort(),
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
        keepReminding: _keepReminding,
        reminderWeekdays: _reminderWeekdays.toList()..sort(),
        substeps: List.of(_substeps),
        vacationStart: _vacationStart?.toIso8601String(),
        vacationEnd: _vacationEnd?.toIso8601String(),
        todoLink: _todoLink,
        coverPath: _coverPath,
        customIcon: _customIcon,
        iconIsImage: _iconIsImage,
        fromLastDone: _fromLastDone,
        archivedAt: _archived
            ? (widget.existing?.archivedAt ??
                DateTime.now().toIso8601String())
            : null,
      );
      await repo.upsertHabit(h);
      if (h.hasReminder) {
        if (h.reminderWeekdays.isEmpty) {
          await ReminderService.instance.scheduleDaily(
            id: id.hashCode,
            title: 'LifeHub',
            body: 'Es hora de: $name',
            hour: h.reminderHour!,
            minute: h.reminderMinute!,
            payload: '$id|done',
          );
        } else {
          for (final wd in h.reminderWeekdays) {
            await ReminderService.instance.scheduleWeekly(
              id: id.hashCode + wd,
              title: 'LifeHub',
              body: 'Es hora de: $name',
              weekday: wd,
              hour: h.reminderHour!,
              minute: h.reminderMinute!,
              payload: '$id|done',
            );
          }
        }
      } else {
        await ReminderService.instance.cancel(id.hashCode);
      }
      ref.invalidate(habitsProvider);
      ref.invalidate(allLogsProvider);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        Navigator.of(context).maybePop();
      }
    }
  }

  Future<void> _delete() async {
    final h = widget.existing;
    if (h == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrar hábito'),
        content: Text('¿Borrar "${h.name}" y todo su historial?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _saving = true);
    try {
      await ref.read(habitRepositoryProvider).deleteHabit(h.id);
      await ReminderService.instance.cancel(h.id.hashCode);
      ref.invalidate(habitsProvider);
      ref.invalidate(allLogsProvider);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        Navigator.of(context).maybePop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar hábito' : 'Nuevo hábito'),
        actions: [
          if (isEdit)
            IconButton(
              onPressed: _saving ? null : _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _saving,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Tipo', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Positivo')),
                ButtonSegment(value: 1, label: Text('Negativo')),
                ButtonSegment(value: 2, label: Text('Cantidad')),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: 16),
            const Text('Frecuencia', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: _interval,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 0, child: Text('Diario')),
                DropdownMenuItem(value: 1, child: Text('Semanal')),
                DropdownMenuItem(value: 2, child: Text('Mensual')),
                DropdownMenuItem(value: 3, child: Text('Días concretos')),
                DropdownMenuItem(value: 4, child: Text('Cada X días')),
              ],
              onChanged: (v) => setState(() => _interval = v ?? 0),
            ),
            if (_interval == 1 || _interval == 2) ...[
              const SizedBox(height: 8),
              TextField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _interval == 1
                      ? 'Veces por semana'
                      : 'Veces por mes',
                  border: const OutlineInputBorder(),
                ),
                controller: TextEditingController(text: _targetFrequency.toString()),
                onChanged: (v) => _targetFrequency = int.tryParse(v) ?? _targetFrequency,
              ),
            ],
            if (_interval == 3) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: [
                  for (var d = 1; d <= 7; d++)
                    FilterChip(
                      label: Text(_weekdayLabel(d)),
                      selected: _weekdays.contains(d),
                      onSelected: (sel) => setState(() {
                        if (sel) {
                          _weekdays.add(d);
                        } else {
                          _weekdays.remove(d);
                        }
                      }),
                    ),
                ],
              ),
            ],
            if (_interval == 4) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Cada X',
                        border: OutlineInputBorder(),
                      ),
                      controller: TextEditingController(text: _scheduleEvery.toString()),
                      onChanged: (v) => _scheduleEvery = int.tryParse(v) ?? _scheduleEvery,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _scheduleUnit,
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('días')),
                        DropdownMenuItem(value: 1, child: Text('semanas')),
                        DropdownMenuItem(value: 2, child: Text('meses')),
                      ],
                      onChanged: (v) => setState(() => _scheduleUnit = v ?? 0),
                    ),
                  ),
                ],
              ),
            ],
            if (_kind == 2) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _targetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Meta diaria',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _unitCtrl,
                decoration: const InputDecoration(
                  labelText: 'Unidad (vasos, km, páginas...)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text('Recordatorio', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _reminderHour == null
                        ? 'Sin recordatorio'
                        : 'A las ${_reminderHour.toString().padLeft(2, '0')}:${_reminderMinute.toString().padLeft(2, '0')}',
                  ),
                ),
                TextButton(
                  onPressed: _pickTime,
                  child: const Text('Elegir hora'),
                ),
                if (_reminderHour != null)
                  TextButton(
                    onPressed: () => setState(() {
                      _reminderHour = null;
                      _reminderMinute = null;
                    }),
                    child: const Text('Quitar'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Seguir recordando aunque esté hecho'),
              value: _keepReminding,
              onChanged: (v) => setState(() => _keepReminding = v),
            ),
            if (_reminderHour != null) ...[
              const SizedBox(height: 8),
              const Text('Días del recordatorio', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                children: [
                  for (var d = 1; d <= 7; d++)
                    FilterChip(
                      label: Text(_weekdayLabel(d)),
                      selected: _reminderWeekdays.contains(d),
                      onSelected: (sel) => setState(() {
                        if (sel) {
                          _reminderWeekdays.add(d);
                        } else {
                          _reminderWeekdays.remove(d);
                        }
                      }),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            const Text('Vacaciones', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _vacationStart == null || _vacationEnd == null
                        ? 'Sin vacaciones'
                        : 'Del ${_vacationStart!.day}/${_vacationStart!.month} al ${_vacationEnd!.day}/${_vacationEnd!.month}',
                  ),
                ),
                TextButton(
                  onPressed: _pickVacation,
                  child: const Text('Elegir fechas'),
                ),
                if (_vacationStart != null)
                  TextButton(
                    onPressed: () => setState(() {
                      _vacationStart = null;
                      _vacationEnd = null;
                    }),
                    child: const Text('Quitar'),
                  ),
              ],
            ),
            if (_interval == 4) ...[
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Contar desde el último hecho'),
                value: _fromLastDone,
                onChanged: (v) => setState(() => _fromLastDone = v),
              ),
            ],
            const SizedBox(height: 16),
            const Text('Portada (ruta de imagen)',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            TextField(
              controller: TextEditingController(text: _coverPath),
              decoration: const InputDecoration(
                labelText: 'Ruta de la imagen',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => _coverPath = v.trim(),
            ),
            const SizedBox(height: 16),
            const Text('Icono propio (texto o imagen)',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            TextField(
              controller: TextEditingController(text: _customIcon),
              decoration: const InputDecoration(
                labelText: 'Emoji o ruta de imagen',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => _customIcon = v.trim(),
            ),
            SwitchListTile(
              title: const Text('El icono es una imagen'),
              value: _iconIsImage,
              onChanged: (v) => setState(() => _iconIsImage = v),
            ),
            const SizedBox(height: 16),
            const Text('Proyecto de to-dos vinculado',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            TextField(
              controller: TextEditingController(text: _todoLink),
              decoration: const InputDecoration(
                labelText: 'Nombre del proyecto (vacío = ninguno)',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => _todoLink = v.trim(),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Archivado'),
              subtitle: const Text('No aparece en Hoy, pero conserva su historial'),
              value: _archived,
              onChanged: (v) => setState(() => _archived = v),
            ),
            const SizedBox(height: 16),
            const Text('Subpasos', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (var i = 0; i < _substeps.length; i++)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(_substeps[i]),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _substeps.removeAt(i)),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _substepCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nuevo subpaso',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    final s = _substepCtrl.text.trim();
                    if (s.isEmpty) return;
                    setState(() {
                      _substeps.add(s);
                      _substepCtrl.clear();
                    });
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Color', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final c in _palette)
                  GestureDetector(
                    onTap: () => setState(() => _color = c),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: _color == c
                            ? Border.all(
                                color: Theme.of(context).colorScheme.onSurface,
                                width: 3,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Icono', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final ic in _icons)
                  GestureDetector(
                    onTap: () => setState(() => _icon = ic),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Color(_color).withValues(alpha: _icon == ic ? 0.3 : 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(_iconFor(ic), color: Color(_color)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Días de descanso', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                for (var d = 1; d <= 7; d++)
                  FilterChip(
                    label: Text(_weekdayLabel(d)),
                    selected: _restDays.contains(d),
                    onSelected: (sel) => setState(() {
                      if (sel) {
                        _restDays.add(d);
                      } else {
                        _restDays.remove(d);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEdit ? 'Guardar cambios' : 'Crear hábito'),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  String _weekdayLabel(int d) {
    const names = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
    return names[d - 1];
  }
}

IconData _iconFor(String name) {
  switch (name) {
    case 'water':
      return LucideIcons.droplet;
    case 'book':
      return LucideIcons.bookOpen;
    case 'run':
      return LucideIcons.footprints;
    case 'sleep':
      return LucideIcons.moon;
    case 'food':
      return LucideIcons.utensils;
    case 'heart':
      return LucideIcons.heart;
    case 'star':
      return LucideIcons.star;
    case 'sun':
      return LucideIcons.sun;
    case 'music':
      return LucideIcons.music;
    case 'code':
      return LucideIcons.code;
    default:
      return LucideIcons.target;
  }
}
