enum TaskStatus { pending, inProgress, done }

class ScheduleTask {
  final String id;
  final String title;
  final String urduHint;
  final int durationWeeks;
  final DateTime startDate;
  final DateTime endDate;
  final TaskStatus status;
  final int colorHex;

  const ScheduleTask({
    required this.id,
    required this.title,
    required this.urduHint,
    required this.durationWeeks,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.colorHex,
  });

  ScheduleTask copyWith({
    int? durationWeeks,
    DateTime? startDate,
    DateTime? endDate,
    TaskStatus? status,
  }) {
    return ScheduleTask(
      id: id,
      title: title,
      urduHint: urduHint,
      durationWeeks: durationWeeks ?? this.durationWeeks,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      colorHex: colorHex,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'urduHint': urduHint,
    'durationWeeks': durationWeeks,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'status': status.name,
    'colorHex': colorHex,
  };

  factory ScheduleTask.fromJson(Map<String, dynamic> json) {
    return ScheduleTask(
      id: json['id'] as String,
      title: json['title'] as String,
      urduHint: json['urduHint'] as String? ?? '',
      durationWeeks: (json['durationWeeks'] as num?)?.toInt() ?? 2,
      startDate:
          DateTime.tryParse(json['startDate'] as String? ?? '') ??
          DateTime.now(),
      endDate:
          DateTime.tryParse(json['endDate'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 14)),
      status: TaskStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => TaskStatus.pending,
      ),
      colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFF0284C7,
    );
  }
}

class SchedulePlannerEngine {
  static const Map<String, double> _plotDurationMultiplier = {
    '3 Marla': 0.80,
    '5 Marla': 1.00,
    '10 Marla': 1.35,
    '1 Kanal': 1.75,
  };

  /// Generates a complete cascaded residential construction schedule for a given plot size & start date.
  static List<ScheduleTask> generateTemplate({
    required String plotSize,
    required DateTime startDate,
  }) {
    final mult = _plotDurationMultiplier[plotSize] ?? 1.0;
    final raw = <(String, String, int, int, TaskStatus)>[
      (
        'Maps, Approval & Plot Demarcation',
        'Naksha pass, demarcation aur pani/bijli',
        2,
        0xFF8B5CF6,
        TaskStatus.done,
      ),
      (
        'Excavation, Termite Spray & Foundation',
        'Khudai, deemak spray aur bunyad (DPC)',
        4,
        0xFFD97706,
        TaskStatus.done,
      ),
      (
        'Ground Floor Walls & RCC Slab (Lanter)',
        'Ground floor brickwork aur chhat',
        6,
        0xFFEA580C,
        TaskStatus.inProgress,
      ),
      (
        'First Floor Brickwork, Mumty & Roof',
        'Pehli manzil, mumty aur slab tarai',
        6,
        0xFF0284C7,
        TaskStatus.pending,
      ),
      (
        'Plumbing, Wiring Conduits & Plaster',
        'PPRC pipes, bijli pipes aur palastar',
        5,
        0xFF0891B2,
        TaskStatus.pending,
      ),
      (
        'Flooring Tiles, Woodwork & Kitchen',
        'Tiles, marble, darwazay aur kitchen',
        6,
        0xFFEC4899,
        TaskStatus.pending,
      ),
      (
        'Paint, Sanitary, Solar & Handover',
        'Paint, fittings aur mukammal tayari',
        4,
        0xFF10B981,
        TaskStatus.pending,
      ),
    ];

    final tasks = <ScheduleTask>[];
    var cursor = startDate;
    for (var i = 0; i < raw.length; i++) {
      final (title, hint, baseWeeks, colorHex, status) = raw[i];
      final weeks = (baseWeeks * mult).round().clamp(1, 20);
      final end = cursor.add(Duration(days: weeks * 7));
      tasks.add(
        ScheduleTask(
          id: 'sch-$i',
          title: title,
          urduHint: hint,
          durationWeeks: weeks,
          startDate: cursor,
          endDate: end,
          status: status,
          colorHex: colorHex,
        ),
      );
      cursor = end;
    }
    return tasks;
  }

  /// Recalculates sequential start/end dates after any duration edit or task addition.
  static List<ScheduleTask> cascadeDates(List<ScheduleTask> tasks) {
    if (tasks.isEmpty) return [];
    final out = <ScheduleTask>[];
    var cursor = tasks.first.startDate;
    for (final t in tasks) {
      final weeks = t.durationWeeks.clamp(1, 52);
      final end = cursor.add(Duration(days: weeks * 7));
      out.add(t.copyWith(durationWeeks: weeks, startDate: cursor, endDate: end));
      cursor = end;
    }
    return out;
  }
}
