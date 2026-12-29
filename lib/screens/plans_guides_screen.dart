import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../data/seed_data.dart';
import '../models/app_models.dart';
import '../services/calculator_engine.dart';
import '../state/app_state.dart';
import 'drawing_qto_screen.dart';

class PlansGuidesScreen extends StatefulWidget {
  final AppState appState;
  final VoidCallback onOpenCalculator;
  final VoidCallback onProjectCreated;

  const PlansGuidesScreen({
    super.key,
    required this.appState,
    required this.onOpenCalculator,
    required this.onProjectCreated,
  });

  @override
  State<PlansGuidesScreen> createState() => _PlansGuidesScreenState();
}

class _PlansGuidesScreenState extends State<PlansGuidesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final List<HousePlan> _plans = SeedData.housePlans();
  final List<GuideStep> _guides = SeedData.constructionGuides();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            labelColor: AppTheme.primaryAmber,
            unselectedLabelColor: Colors.grey.shade600,
            indicatorColor: AppTheme.primaryAmber,
            tabs: const [
              Tab(text: 'DWG/PDF QTO'),
              Tab(text: '2D House Maps'),
              Tab(text: 'Guide'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              DrawingQtoScreen(
                appState: widget.appState,
                onProjectCreated: widget.onProjectCreated,
              ),
              _buildPlansTab(),
              _buildGuidesTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlansTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _plans.length,
      itemBuilder: (_, idx) {
        final plan = _plans[idx];
        final est = CalculatorEngine.calculate(
          coveredAreaSqFt: plan.coveredAreaSqFt,
          includeFinishing: true,
          quality: ConstructionQuality.standard,
          rates: widget.appState.rateCard,
        );

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        plan.plotSize,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        plan.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${plan.dimensions} • ${plan.coveredAreaSqFt.round()} sq.ft • ${plan.bedrooms} Bed • ${plan.bathrooms} Bath • ${plan.floors} Floors',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 195,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.darkSlate.withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CustomPaint(
                      painter: _FloorPlanPainter(plan.rooms),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(plan.highlights, style: const TextStyle(fontSize: 12.5)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Est. Complete Cost (A-Class)',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          Text(
                            PkrFormatter.compact(est.totalCost),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: AppTheme.emerald,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        widget.appState.loadPlanIntoCalculator(plan);
                        widget.onOpenCalculator();
                      },
                      icon: const Icon(Icons.calculate, size: 16),
                      label: const Text('Estimate Plan'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGuidesTab() {
    final totalItems = _guides.fold<int>(0, (s, g) => s + g.checklist.length);
    final doneItems = widget.appState.completedChecklistKeys.length;
    final ratio = totalItems > 0 ? doneItems / totalItems : 0.0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF059669), Color(0xFF0284C7)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Construction Quality Checklist',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Text(
                    '$doneItems / $totalItems Done',
                    style: const TextStyle(
                      color: Color(0xFFFEF08A),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: Colors.white24,
                  color: const Color(0xFFFEF08A),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ..._guides.map(
          (step) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              initiallyExpanded: step.order <= 2,
              leading: CircleAvatar(
                backgroundColor: AppTheme.primaryAmber.withValues(alpha: 0.16),
                child: Text(
                  '${step.order}',
                  style: const TextStyle(
                    color: AppTheme.primaryAmber,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              title: Text(
                step.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                '${step.urduSubtitle} • ${step.durationEstimate}',
                style: const TextStyle(fontSize: 11.5),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.tips_and_updates,
                        size: 16,
                        color: AppTheme.primaryAmber,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          step.proTip,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ...List.generate(step.checklist.length, (i) {
                  final key = '${step.id}:$i';
                  final checked = widget.appState.completedChecklistKeys
                      .contains(key);
                  return CheckboxListTile(
                    value: checked,
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppTheme.emerald,
                    title: Text(
                      step.checklist[i],
                      style: TextStyle(
                        fontSize: 13,
                        decoration: checked ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    onChanged: (_) => widget.appState.toggleChecklistItem(key),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FloorPlanPainter extends CustomPainter {
  final List<FloorRoomRect> rooms;

  const _FloorPlanPainter(this.rooms);

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 0.7;

    for (double x = 0; x < size.width; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 20) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final borderPaint = Paint()
      ..color = AppTheme.darkSlate
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    for (final room in rooms) {
      final rect = Rect.fromLTWH(
        room.left * size.width,
        room.top * size.height,
        room.width * size.width,
        room.height * size.height,
      );
      final fillPaint = Paint()..color = Color(room.colorHex);
      canvas.drawRect(rect, fillPaint);
      canvas.drawRect(rect, borderPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: '${room.label}\n${room.sizeText}',
          style: const TextStyle(
            color: AppTheme.darkSlate,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: rect.width - 4);

      tp.paint(
        canvas,
        Offset(
          rect.left + (rect.width - tp.width) / 2,
          rect.top + (rect.height - tp.height) / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FloorPlanPainter oldDelegate) =>
      oldDelegate.rooms != rooms;
}
