import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/schedule_models.dart';
import '../state/app_state.dart';

class SchedulePlannerTab extends StatelessWidget {
  final AppState appState;

  const SchedulePlannerTab({super.key, required this.appState});

  void _openAddTaskDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final hintCtrl = TextEditingController();
    final weeksCtrl = TextEditingController(text: '2');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Custom Schedule Milestone'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Task Title (e.g. Gate & Boundary Wall)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: hintCtrl,
              decoration: const InputDecoration(
                labelText: 'Short Note / Detail',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: weeksCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Duration (Weeks)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              appState.addCustomScheduleTask(
                title: titleCtrl.text.trim(),
                urduHint: hintCtrl.text.trim().isEmpty
                    ? 'Custom milestone'
                    : hintCtrl.text.trim(),
                durationWeeks: int.tryParse(weeksCtrl.text.trim()) ?? 2,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Add Task'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = appState.scheduleTasks;
    final totalWeeks = tasks.fold<int>(0, (s, t) => s + t.durationWeeks);
    final doneCount = tasks.where((t) => t.status == TaskStatus.done).length;
    final handoverDate = tasks.isNotEmpty ? tasks.last.endDate : DateTime.now();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Colorful Handover Summary Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4F46E5), Color(0xFF0284C7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Easy Construction Schedule',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(
                      '$doneCount/${tasks.length} Done',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Total Duration: $totalWeeks Weeks (~${(totalWeeks / 4.3).toStringAsFixed(1)} Months)',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
              Text(
                'Expected Handover: ${PkrFormatter.dateShort(handoverDate)}',
                style: const TextStyle(
                  color: Color(0xFFFEF08A),
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 1-Tap Auto-Generate by Plot Size
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '1-Tap Auto Schedule Banayein (Plot Size):',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: ['3 Marla', '5 Marla', '10 Marla', '1 Kanal'].map((
                    size,
                  ) {
                    final selected = appState.schedulePlotSize == size;
                    return ChoiceChip(
                      label: Text(size),
                      selected: selected,
                      selectedColor: AppTheme.primaryAmber.withValues(
                        alpha: 0.22,
                      ),
                      onSelected: (_) => appState.regenerateSchedule(
                        plotSize: size,
                        startDate: DateTime.now(),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _openAddTaskDialog(context),
            icon: const Icon(Icons.add_task),
            label: const Text('Add Custom Task / Milestone'),
          ),
        ),
        const SizedBox(height: 12),

        // Visual Gantt-style Stage Cards
        ...tasks.asMap().entries.map((entry) {
          final idx = entry.key;
          final task = entry.value;
          final color = Color(task.colorHex);
          final (statusLabel, statusColor) = switch (task.status) {
            TaskStatus.done => ('DONE', AppTheme.emerald),
            TaskStatus.inProgress => ('WORKING', AppTheme.primaryAmber),
            TaskStatus.pending => ('PENDING', Colors.blueGrey),
          };
          final barFraction = totalWeeks > 0
              ? (task.durationWeeks / totalWeeks).clamp(0.12, 1.0)
              : 0.2;

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: color.withValues(alpha: 0.18),
                        child: Text(
                          '${idx + 1}',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              task.urduHint,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ActionChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: statusColor,
                          ),
                        ),
                        backgroundColor: statusColor.withValues(alpha: 0.14),
                        side: BorderSide.none,
                        onPressed: () =>
                            appState.cycleScheduleTaskStatus(task.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Visual Gantt Duration Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: barFraction,
                      minHeight: 7,
                      backgroundColor: const Color(0xFFE2E8F0),
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${PkrFormatter.dateShort(task.startDate)} → ${PkrFormatter.dateShort(task.endDate)}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.remove_circle_outline, size: 18),
                        onPressed: () =>
                            appState.adjustScheduleTaskWeeks(task.id, -1),
                      ),
                      Text(
                        '${task.durationWeeks} wk',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        onPressed: () =>
                            appState.adjustScheduleTaskWeeks(task.id, 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
