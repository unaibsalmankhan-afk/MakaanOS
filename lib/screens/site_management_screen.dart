import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/app_models.dart';
import '../state/app_state.dart';
import 'schedule_planner_tab.dart';

class SiteManagementScreen extends StatefulWidget {
  final AppState appState;

  const SiteManagementScreen({super.key, required this.appState});

  @override
  State<SiteManagementScreen> createState() => _SiteManagementScreenState();
}

class _SiteManagementScreenState extends State<SiteManagementScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddExpenseSheet(ConstructionProject project) {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final vendorCtrl = TextEditingController();
    String category = 'Material';
    bool isPaid = true;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add Khata / Expense Entry',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Item / Bill Title (e.g. 100 Cement Bags)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount (PKR)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: vendorCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Supplier / Thekedar Name',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(value: 'Material', child: Text('Material')),
                    DropdownMenuItem(value: 'Labor', child: Text('Labor')),
                    DropdownMenuItem(
                      value: 'Contractor',
                      child: Text('Contractor'),
                    ),
                    DropdownMenuItem(
                      value: 'Transport',
                      child: Text('Transport / Misc'),
                    ),
                  ],
                  onChanged: (v) =>
                      setSheetState(() => category = v ?? 'Material'),
                ),
                SwitchListTile(
                  value: isPaid,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Amount Paid? (Uncheck for Udhaar/Pending)'),
                  onChanged: (v) => setSheetState(() => isPaid = v),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final amount = double.tryParse(amountCtrl.text.trim());
                      if (titleCtrl.text.trim().isEmpty || amount == null) {
                        return;
                      }
                      widget.appState.addExpense(
                        project.id,
                        ExpenseItem(
                          id: 'exp-${DateTime.now().millisecondsSinceEpoch}',
                          title: titleCtrl.text.trim(),
                          category: category,
                          amount: amount,
                          date: DateTime.now(),
                          isPaid: isPaid,
                          vendor: vendorCtrl.text.trim().isEmpty
                              ? 'Local Vendor'
                              : vendorCtrl.text.trim(),
                        ),
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Save Expense'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddWorkerSheet(ConstructionProject project) {
    final nameCtrl = TextEditingController();
    final wageCtrl = TextEditingController(text: '2500');
    String role = 'Mistri';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Site Worker (Hazri List)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Worker Name'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: role,
                decoration: const InputDecoration(labelText: 'Trade / Role'),
                items: const [
                  DropdownMenuItem(value: 'Head Mistri', child: Text('Head Mistri')),
                  DropdownMenuItem(value: 'Mistri', child: Text('Mistri')),
                  DropdownMenuItem(value: 'Mazdoor', child: Text('Mazdoor')),
                  DropdownMenuItem(
                    value: 'Steel Fixer',
                    child: Text('Steel Fixer'),
                  ),
                  DropdownMenuItem(
                    value: 'Electrician',
                    child: Text('Electrician'),
                  ),
                  DropdownMenuItem(value: 'Plumber', child: Text('Plumber')),
                ],
                onChanged: (v) => setSheetState(() => role = v ?? 'Mistri'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: wageCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Daily Dihadi / Wage (PKR)',
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final wage = double.tryParse(wageCtrl.text.trim()) ?? 1800;
                    if (nameCtrl.text.trim().isEmpty) return;
                    widget.appState.addWorker(
                      project.id,
                      LaborWorker(
                        id: 'w-${DateTime.now().millisecondsSinceEpoch}',
                        name: nameCtrl.text.trim(),
                        role: role,
                        dailyWage: wage,
                        todayStatus: AttendanceStatus.present,
                        daysWorkedThisMonth: 0,
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Add Worker'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddLogSheet(ConstructionProject project) {
    final stageCtrl = TextEditingController(text: project.currentStage);
    final noteCtrl = TextEditingController();
    final workersCtrl = TextEditingController(
      text: project.workers
          .where((w) => w.todayStatus != AttendanceStatus.absent)
          .length
          .toString(),
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Daily Site Work Log',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: stageCtrl,
              decoration: const InputDecoration(labelText: 'Stage / Activity'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: workersCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Workers On Site'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Aaj Ka Kaam / Site Progress Note',
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (noteCtrl.text.trim().isEmpty) return;
                  widget.appState.addSiteLog(
                    project.id,
                    DailySiteLog(
                      id: 'log-${DateTime.now().millisecondsSinceEpoch}',
                      date: DateTime.now(),
                      stage: stageCtrl.text.trim().isEmpty
                          ? 'General'
                          : stageCtrl.text.trim(),
                      note: noteCtrl.text.trim(),
                      workersPresent: int.tryParse(workersCtrl.text) ?? 0,
                    ),
                  );
                  Navigator.pop(ctx);
                },
                child: const Text('Save Daily Log'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.appState.activeProject;
    final projects = widget.appState.projects;

    return Column(
      children: [
        // Project Selector Header
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: project.id,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Active Construction Site',
                  prefixIcon: Icon(Icons.location_city_rounded),
                ),
                items: projects
                    .map(
                      (p) => DropdownMenuItem(
                        value: p.id,
                        child: Text(
                          '${p.name} (${p.plotSizeLabel})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (id) {
                  if (id != null) widget.appState.setActiveProject(id);
                },
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Progress: ${project.progressPercent.round()}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      value: project.progressPercent,
                      min: 0,
                      max: 100,
                      divisions: 20,
                      activeColor: AppTheme.primaryAmber,
                      onChanged: (val) => widget.appState.updateProjectProgress(
                        project.id,
                        val,
                      ),
                    ),
                  ),
                ],
              ),
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: AppTheme.primaryAmber,
                unselectedLabelColor: Colors.grey.shade600,
                indicatorColor: AppTheme.primaryAmber,
                tabs: const [
                  Tab(text: 'Khata / Bills'),
                  Tab(text: 'Labor Hazri'),
                  Tab(text: 'Schedule / Plan'),
                  Tab(text: 'Daily Diary'),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildKhataTab(project),
              _buildHazriTab(project),
              SchedulePlannerTab(appState: widget.appState),
              _buildDiaryTab(project),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKhataTab(ConstructionProject project) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryBox(
                title: 'Paid Kharch',
                value: PkrFormatter.compact(project.paidSpent),
                color: AppTheme.emerald,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryBox(
                title: 'Pending Udhaar',
                value: PkrFormatter.compact(project.pendingDues),
                color: Colors.deepOrange,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryBox(
                title: 'Remaining',
                value: PkrFormatter.compact(project.remainingBudget),
                color: const Color(0xFF2563EB),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _showAddExpenseSheet(project),
            icon: const Icon(Icons.add),
            label: const Text('Add Expense / Bill'),
          ),
        ),
        const SizedBox(height: 12),
        if (project.expenses.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('Abhi koi khata entry nahi. Upar se bill add karein.'),
              ),
            ),
          )
        else
          ...project.expenses.map(
            (e) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: e.isPaid
                      ? AppTheme.emerald.withValues(alpha: 0.14)
                      : Colors.deepOrange.withValues(alpha: 0.14),
                  child: Icon(
                    e.isPaid ? Icons.check_circle : Icons.pending_actions,
                    color: e.isPaid ? AppTheme.emerald : Colors.deepOrange,
                  ),
                ),
                title: Text(
                  e.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  '${e.category} • ${e.vendor} • ${PkrFormatter.dateShort(e.date)}',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      PkrFormatter.compact(e.amount),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    InkWell(
                      onTap: () =>
                          widget.appState.toggleExpensePaid(project.id, e.id),
                      child: Text(
                        e.isPaid ? 'PAID (Tap toggle)' : 'PENDING (Mark Paid)',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: e.isPaid ? AppTheme.emerald : Colors.deepOrange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHazriTab(ConstructionProject project) {
    final presentCount = project.workers
        .where((w) => w.todayStatus == AttendanceStatus.present)
        .length;
    final halfCount = project.workers
        .where((w) => w.todayStatus == AttendanceStatus.halfDay)
        .length;
    final totalPayable = project.workers.fold<double>(
      0,
      (sum, w) => sum + w.payableEstimate,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppTheme.darkSlate,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Aaj Ki Hazri Summary',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$presentCount Full • $halfCount Half-Day',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Monthly Payable',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      PkrFormatter.compact(totalPayable),
                      style: const TextStyle(
                        color: Color(0xFFFCD34D),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _showAddWorkerSheet(project),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add Mistri / Mazdoor'),
          ),
        ),
        const SizedBox(height: 10),
        if (project.workers.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('Koi worker shamil nahi. Upar se worker add karein.'),
              ),
            ),
          )
        else
          ...project.workers.map((w) {
            final (badgeText, badgeColor) = switch (w.todayStatus) {
              AttendanceStatus.present => ('PRESENT', AppTheme.emerald),
              AttendanceStatus.halfDay => ('HALF DAY', AppTheme.primaryAmber),
              AttendanceStatus.absent => ('ABSENT', Colors.redAccent),
            };
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: badgeColor.withValues(alpha: 0.16),
                  child: Text(
                    w.name.isNotEmpty ? w.name[0].toUpperCase() : 'W',
                    style: TextStyle(
                      color: badgeColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                title: Text(
                  w.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${w.role} • Rs. ${w.dailyWage.round()}/day • Est: ${PkrFormatter.compact(w.payableEstimate)}',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: ActionChip(
                  label: Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                  backgroundColor: badgeColor.withValues(alpha: 0.12),
                  side: BorderSide.none,
                  onPressed: () =>
                      widget.appState.cycleWorkerAttendance(project.id, w.id),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildDiaryTab(ConstructionProject project) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _showAddLogSheet(project),
            icon: const Icon(Icons.note_add),
            label: const Text('Add Today\'s Site Log'),
          ),
        ),
        const SizedBox(height: 12),
        ...project.logs.map(
          (log) => Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(
                        label: Text(
                          log.stage,
                          style: const TextStyle(fontSize: 11),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      const Spacer(),
                      Text(
                        '${PkrFormatter.dateShort(log.date)} • ${log.workersPresent} workers',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(log.note, style: const TextStyle(fontSize: 13.5)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _SummaryBox({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
