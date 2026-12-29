import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/app_models.dart';
import '../services/calculator_engine.dart';
import '../state/app_state.dart';

class CalculatorScreen extends StatefulWidget {
  final AppState appState;
  final VoidCallback onProjectCreated;

  const CalculatorScreen({
    super.key,
    required this.appState,
    required this.onProjectCreated,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _selectedPreset = '5 Marla';
  bool _useCustomSqFt = false;
  final TextEditingController _customAreaCtrl = TextEditingController(
    text: '1920',
  );
  int _floors = 2;
  bool _includeBasement = false;
  bool _includeMumty = true;
  bool _includeFinishing = true;
  ConstructionQuality _quality = ConstructionQuality.standard;

  @override
  void initState() {
    super.initState();
    _applyPendingPresetIfAny();
  }

  @override
  void didUpdateWidget(covariant CalculatorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _applyPendingPresetIfAny();
  }

  void _applyPendingPresetIfAny() {
    final sqFt = widget.appState.pendingCalcSqFt;
    if (sqFt != null) {
      _useCustomSqFt = true;
      _customAreaCtrl.text = sqFt.round().toString();
      if (widget.appState.pendingCalcFloors != null) {
        _floors = widget.appState.pendingCalcFloors!;
      }
      widget.appState.clearPendingCalcPreset();
    }
  }

  @override
  void dispose() {
    _customAreaCtrl.dispose();
    super.dispose();
  }

  double _currentCoveredArea() {
    if (_useCustomSqFt) {
      return double.tryParse(_customAreaCtrl.text.trim()) ?? 1500;
    }
    final ground =
        CalculatorEngine.marlaPresetsSqFtPerFloor[_selectedPreset] ?? 1020;
    return CalculatorEngine.computeCoveredArea(
      singleFloorSqFt: ground,
      floors: _floors,
      includeBasement: _includeBasement,
      includeMumty: _includeMumty,
    );
  }

  void _openRateEditor() {
    final r = widget.appState.rateCard;
    final cementCtrl = TextEditingController(text: r.cementPerBag.toString());
    final brickCtrl = TextEditingController(text: r.brickPerUnit.toString());
    final steelCtrl = TextEditingController(text: r.steelPerKg.toString());
    final sandCtrl = TextEditingController(text: r.sandPerCft.toString());
    final crushCtrl = TextEditingController(text: r.crushPerCft.toString());
    final laborCtrl = TextEditingController(
      text: r.laborGreyPerSqFt.toString(),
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Live Market Rates (PKR)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _rateField(cementCtrl, 'Cement (Rs. / 50kg bag)'),
              const SizedBox(height: 10),
              _rateField(brickCtrl, 'Awwal Brick (Rs. / brick)'),
              const SizedBox(height: 10),
              _rateField(steelCtrl, 'Deformed Steel 60G (Rs. / kg)'),
              const SizedBox(height: 10),
              _rateField(sandCtrl, 'Sand / Rait (Rs. / cft)'),
              const SizedBox(height: 10),
              _rateField(crushCtrl, 'Crush / Bajri (Rs. / cft)'),
              const SizedBox(height: 10),
              _rateField(laborCtrl, 'Grey Structure Labor (Rs. / sq.ft)'),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    widget.appState.updateRateCard(
                      r.copyWith(
                        cementPerBag:
                            double.tryParse(cementCtrl.text) ?? r.cementPerBag,
                        brickPerUnit:
                            double.tryParse(brickCtrl.text) ?? r.brickPerUnit,
                        steelPerKg:
                            double.tryParse(steelCtrl.text) ?? r.steelPerKg,
                        sandPerCft:
                            double.tryParse(sandCtrl.text) ?? r.sandPerCft,
                        crushPerCft:
                            double.tryParse(crushCtrl.text) ?? r.crushPerCft,
                        laborGreyPerSqFt:
                            double.tryParse(laborCtrl.text) ??
                            r.laborGreyPerSqFt,
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save Rates'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rateField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
    );
  }

  void _saveAsProject(EstimateResult result) {
    final nameCtrl = TextEditingController(
      text: _useCustomSqFt
          ? 'My ${result.coveredAreaSqFt.round()} Sq.Ft Project'
          : '$_selectedPreset House ($_floors Floor)',
    );
    final locCtrl = TextEditingController(text: 'Lahore');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save Estimate as Site Project'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Project Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: locCtrl,
              decoration: const InputDecoration(labelText: 'City / Society'),
            ),
            const SizedBox(height: 10),
            Text(
              'Budget: ${PkrFormatter.compact(result.totalCost)} (${result.coveredAreaSqFt.round()} sq.ft)',
              style: const TextStyle(fontWeight: FontWeight.w600),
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
              widget.appState.addProject(
                name: nameCtrl.text.trim().isEmpty
                    ? 'New Construction Site'
                    : nameCtrl.text.trim(),
                location: locCtrl.text.trim().isEmpty
                    ? 'Pakistan'
                    : locCtrl.text.trim(),
                plotSizeLabel: _useCustomSqFt
                    ? '${result.coveredAreaSqFt.round()} sq.ft'
                    : '$_selectedPreset • $_floors Floor',
                coveredAreaSqFt: result.coveredAreaSqFt,
                totalBudget: result.totalCost,
              );
              Navigator.pop(ctx);
              widget.onProjectCreated();
            },
            child: const Text('Create Site'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final area = _currentCoveredArea();
    final result = CalculatorEngine.calculate(
      coveredAreaSqFt: area,
      includeFinishing: _includeFinishing,
      quality: _quality,
      rates: widget.appState.rateCard,
    );
    final isUrdu = widget.appState.romanUrduLabels;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Result Summary Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFEA580C), Color(0xFFD97706), Color(0xFF0F172A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Live • ${widget.appState.ratesMonthLabel} (${widget.appState.selectedCity})',
                      style: const TextStyle(
                        color: Color(0xFFFEF08A),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: widget.appState.refreshLiveMonthlyRates,
                    icon: const Icon(
                      Icons.refresh,
                      size: 15,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Sync',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _openRateEditor,
                    icon: const Icon(
                      Icons.tune,
                      size: 15,
                      color: Color(0xFFFCD34D),
                    ),
                    label: const Text(
                      'Edit Rates',
                      style: TextStyle(color: Color(0xFFFCD34D), fontSize: 12),
                    ),
                  ),
                ],
              ),
              Text(
                PkrFormatter.compact(result.totalCost),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${PkrFormatter.full(result.totalCost)}  •  Rs. ${result.costPerSqFt.round()}/sq.ft',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _DarkStat(
                      label: 'Covered Area',
                      value: '${result.coveredAreaSqFt.round()} sq.ft',
                    ),
                  ),
                  Expanded(
                    child: _DarkStat(
                      label: 'Grey Structure',
                      value: PkrFormatter.compact(result.greyStructureCost),
                    ),
                  ),
                  Expanded(
                    child: _DarkStat(
                      label: 'Finishing',
                      value: _includeFinishing
                          ? PkrFormatter.compact(result.finishingCost)
                          : 'Excluded',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Configuration Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      isUrdu ? 'Plot Size Chunein' : 'Plot Size / Area',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () =>
                          setState(() => _useCustomSqFt = !_useCustomSqFt),
                      child: Text(
                        _useCustomSqFt ? 'Use Marla Presets' : 'Custom Sq.Ft',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_useCustomSqFt)
                  TextField(
                    controller: _customAreaCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Total Covered Area (sq. ft.)',
                      suffixText: 'sq.ft',
                    ),
                  )
                else ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CalculatorEngine.marlaPresetsSqFtPerFloor.keys
                        .map((preset) {
                          final selected = _selectedPreset == preset;
                          return ChoiceChip(
                            label: Text(preset),
                            selected: selected,
                            selectedColor: AppTheme.primaryAmber.withValues(
                              alpha: 0.2,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedPreset = preset),
                          );
                        })
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Text(
                        'Floors (Manzil):',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 1, label: Text('Single')),
                            ButtonSegment(value: 2, label: Text('Double')),
                            ButtonSegment(value: 3, label: Text('Triple')),
                          ],
                          selected: {_floors},
                          onSelectionChanged: (s) =>
                              setState(() => _floors = s.first),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: CheckboxListTile(
                          value: _includeBasement,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: const Text('Basement'),
                          onChanged: (v) =>
                              setState(() => _includeBasement = v ?? false),
                        ),
                      ),
                      Expanded(
                        child: CheckboxListTile(
                          value: _includeMumty,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: const Text('Mumty'),
                          onChanged: (v) =>
                              setState(() => _includeMumty = v ?? true),
                        ),
                      ),
                    ],
                  ),
                ],
                const Divider(height: 20),
                SwitchListTile(
                  value: _includeFinishing,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    isUrdu
                        ? 'Complete Finishing Shamil Karein'
                        : 'Include Complete Finishing',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    _includeFinishing
                        ? 'Tiles, woodwork, sanitary, wiring & paint'
                        : 'Sirf Grey Structure estimate',
                    style: const TextStyle(fontSize: 12),
                  ),
                  onChanged: (v) => setState(() => _includeFinishing = v),
                ),
                if (_includeFinishing) ...[
                  const SizedBox(height: 8),
                  SegmentedButton<ConstructionQuality>(
                    segments: const [
                      ButtonSegment(
                        value: ConstructionQuality.economy,
                        label: Text('Economy'),
                      ),
                      ButtonSegment(
                        value: ConstructionQuality.standard,
                        label: Text('A-Class'),
                      ),
                      ButtonSegment(
                        value: ConstructionQuality.premium,
                        label: Text('A+ Luxury'),
                      ),
                    ],
                    selected: {_quality},
                    onSelectionChanged: (s) =>
                        setState(() => _quality = s.first),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Key Quantities Grid
        Text(
          isUrdu ? 'Main Materials Miqdaar (BOQ)' : 'Core Material Quantities',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _MaterialPill(
              title: 'Cement',
              value: '${PkrFormatter.withCommas(result.cementBags)} Bags',
            ),
            _MaterialPill(
              title: 'Bricks (Eent)',
              value: PkrFormatter.withCommas(result.bricksCount),
            ),
            _MaterialPill(
              title: 'Steel (Sariya)',
              value: '${(result.steelKg / 1000).toStringAsFixed(2)} Tons',
            ),
            _MaterialPill(
              title: 'Sand (Rait)',
              value: '${PkrFormatter.withCommas(result.sandCft)} cft',
            ),
            _MaterialPill(
              title: 'Crush (Bajri)',
              value: '${PkrFormatter.withCommas(result.crushCft)} cft',
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Detailed BOQ Table
        Text(
          isUrdu ? 'Tafseeli Cost Breakdown' : 'Detailed BOQ Breakdown',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: result.items.map((item) {
              return ListTile(
                dense: true,
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: item.isFinishing
                      ? const Color(0xFFEDE9FE)
                      : const Color(0xFFFEF3C7),
                  child: Icon(
                    item.isFinishing ? Icons.brush : Icons.foundation,
                    size: 16,
                    color: item.isFinishing
                        ? const Color(0xFF7C3AED)
                        : AppTheme.primaryAmber,
                  ),
                ),
                title: Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                subtitle: Text(
                  '${item.quantityText} • ${item.unitRateText}',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: Text(
                  PkrFormatter.compact(item.totalCost),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _saveAsProject(result),
            icon: const Icon(Icons.add_home_work),
            label: Text(
              isUrdu
                  ? 'Is Estimate Ko Naye Project Mein Save Karein'
                  : 'Save Estimate as New Site Project',
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _DarkStat extends StatelessWidget {
  final String label;
  final String value;

  const _DarkStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 10),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _MaterialPill extends StatelessWidget {
  final String title;
  final String value;

  const _MaterialPill({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
