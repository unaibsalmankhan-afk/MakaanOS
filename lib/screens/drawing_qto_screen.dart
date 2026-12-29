import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../core/file_reader.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/qto_models.dart';
import '../services/drawing_qto_engine.dart';
import '../state/app_state.dart';

class DrawingQtoScreen extends StatefulWidget {
  final AppState appState;
  final VoidCallback onProjectCreated;

  const DrawingQtoScreen({
    super.key,
    required this.appState,
    required this.onProjectCreated,
  });

  @override
  State<DrawingQtoScreen> createState() => _DrawingQtoScreenState();
}

class _DrawingQtoScreenState extends State<DrawingQtoScreen> {
  TakeoffItemType _activeTool = TakeoffItemType.outerWall9Inch;
  Offset? _dragStartNorm;
  Offset? _dragEndNorm;

  String _toolLabel(TakeoffItemType type) => switch (type) {
    TakeoffItemType.outerWall9Inch => '9" Wall (ft)',
    TakeoffItemType.partitionWall45Inch => '4.5" Wall (ft)',
    TakeoffItemType.rccSlab => 'RCC Slab (sq.ft)',
    TakeoffItemType.floorTiles => 'Floor Tiles',
    TakeoffItemType.rccColumn => 'Column (nos)',
    TakeoffItemType.door => 'Door (nos)',
    TakeoffItemType.window => 'Window (nos)',
  };

  Color _toolColor(TakeoffItemType type) => switch (type) {
    TakeoffItemType.outerWall9Inch => AppTheme.primaryAmber,
    TakeoffItemType.partitionWall45Inch => const Color(0xFFEA580C),
    TakeoffItemType.rccSlab => const Color(0xFF2563EB),
    TakeoffItemType.floorTiles => AppTheme.emerald,
    TakeoffItemType.rccColumn => const Color(0xFF7C3AED),
    TakeoffItemType.door => const Color(0xFFDB2777),
    TakeoffItemType.window => const Color(0xFF0891B2),
  };

  bool _isCountTool(TakeoffItemType t) =>
      t == TakeoffItemType.rccColumn ||
      t == TakeoffItemType.door ||
      t == TakeoffItemType.window;

  bool _isAreaTool(TakeoffItemType t) =>
      t == TakeoffItemType.rccSlab || t == TakeoffItemType.floorTiles;

  void _openImportDrawingSheet() {
    final pathCtrl = TextEditingController();
    final nameCtrl = TextEditingController(text: 'Ground_Floor_Plan.dwg');
    final widthCtrl = TextEditingController(text: '25');
    final depthCtrl = TextEditingController(text: '45');
    DrawingFormat chosenFormat = DrawingFormat.dwg;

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
                  'Import DWG / DXF / PDF Drawing',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'DWG header/layers, DXF CAD vectors, ya PDF sheet import karein aur scale set karke QTO nikalein.',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 12),
                SegmentedButton<DrawingFormat>(
                  segments: const [
                    ButtonSegment(value: DrawingFormat.dwg, label: Text('DWG')),
                    ButtonSegment(value: DrawingFormat.dxf, label: Text('DXF')),
                    ButtonSegment(value: DrawingFormat.pdf, label: Text('PDF')),
                  ],
                  selected: {chosenFormat},
                  onSelectionChanged: (s) {
                    setSheetState(() {
                      chosenFormat = s.first;
                      final base = nameCtrl.text
                          .replaceAll(RegExp(r'\.(dwg|dxf|pdf)$', caseSensitive: false), '');
                      nameCtrl.text = '$base.${chosenFormat.name}';
                    });
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Drawing File Name',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pathCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Optional Local File Path (e.g. /storage/.../plan.dxf)',
                    hintText: 'Leave empty to initialize calibrated sheet',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: widthCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Plot Width (ft)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: depthCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Plot Depth (ft)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Import & Calibrate Drawing'),
                    onPressed: () async {
                      final w = double.tryParse(widthCtrl.text.trim()) ?? 25;
                      final d = double.tryParse(depthCtrl.text.trim()) ?? 45;
                      final rawName = nameCtrl.text.trim().isEmpty
                          ? 'Imported_Plan.${chosenFormat.name}'
                          : nameCtrl.text.trim();

                      List<int> bytes = [];
                      if (pathCtrl.text.trim().isNotEmpty) {
                        final read = await DrawingFileReader.readBytes(
                          pathCtrl.text.trim(),
                        );
                        if (read != null) bytes = read;
                      }
                      if (bytes.isEmpty) {
                        bytes = switch (chosenFormat) {
                          DrawingFormat.dwg => 'AC1032'.codeUnits,
                          DrawingFormat.pdf => '%PDF-1.7\n/Type /Page\n'.codeUnits,
                          DrawingFormat.dxf =>
                            '0\nSECTION\n2\nENTITIES\n0\nLINE\n8\nA-WALL\n10\n0\n20\n0\n11\n$w\n21\n0\n0\nLINE\n8\nA-WALL\n10\n0\n20\n0\n11\n0\n21\n$d\n0\nENDSEC\n0\nEOF'
                                .codeUnits,
                        };
                      }

                      final doc = DrawingQtoEngine.parseDrawingBytes(
                        fileName: rawName,
                        bytes: bytes,
                        defaultWidthFt: w,
                        defaultDepthFt: d,
                      );
                      widget.appState.addDrawing(doc);
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Imported ${doc.fileName} (${doc.detectedVersion})',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openScaleSheet(DrawingDocument doc) {
    final wCtrl = TextEditingController(text: doc.plotWidthFt.toString());
    final dCtrl = TextEditingController(text: doc.plotDepthFt.toString());
    final scaleCtrl = TextEditingController(text: doc.scaleLabel);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Calibrate Drawing Scale'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: wCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Reference Width (ft)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: dCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Reference Depth (ft)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: scaleCtrl,
              decoration: const InputDecoration(
                labelText: 'Scale Label (e.g. 1:100 or 1/8" = 1\'-0")',
              ),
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
              widget.appState.updateDrawingScale(
                drawingId: doc.id,
                widthFt: double.tryParse(wCtrl.text) ?? doc.plotWidthFt,
                depthFt: double.tryParse(dCtrl.text) ?? doc.plotDepthFt,
                scaleLabel: scaleCtrl.text.trim().isEmpty
                    ? doc.scaleLabel
                    : scaleCtrl.text.trim(),
              );
              Navigator.pop(ctx);
            },
            child: const Text('Apply Scale'),
          ),
        ],
      ),
    );
  }

  void _openManualAddSheet(DrawingDocument doc) {
    final labelCtrl = TextEditingController(
      text: 'Custom ${_toolLabel(_activeTool)}',
    );
    final valCtrl = TextEditingController(
      text: _isCountTool(_activeTool)
          ? '2'
          : _isAreaTool(_activeTool)
          ? '240'
          : '25',
    );
    final heightCtrl = TextEditingController(
      text: _activeTool == TakeoffItemType.rccSlab ? '5.5' : '10.5',
    );
    TakeoffItemType type = _activeTool;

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
                'Add Takeoff Measurement',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<TakeoffItemType>(
                initialValue: type,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Element Type'),
                items: TakeoffItemType.values
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(_toolLabel(t)),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setSheetState(() {
                    type = v;
                    heightCtrl.text = v == TakeoffItemType.rccSlab
                        ? '5.5'
                        : '10.5';
                  });
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: labelCtrl,
                decoration: const InputDecoration(labelText: 'Label / Room'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: valCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _isCountTool(type)
                            ? 'Count (nos)'
                            : _isAreaTool(type)
                            ? 'Area (sq.ft)'
                            : 'Length (rft)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: heightCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: type == TakeoffItemType.rccSlab
                            ? 'Thickness (inch)'
                            : 'Height (ft)',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final v = double.tryParse(valCtrl.text.trim());
                    if (v == null || v <= 0) return;
                    widget.appState.addTakeoffMeasurement(
                      doc.id,
                      TakeoffMeasurement(
                        id: 'tm-${DateTime.now().millisecondsSinceEpoch}',
                        label: labelCtrl.text.trim().isEmpty
                            ? _toolLabel(type)
                            : labelCtrl.text.trim(),
                        type: type,
                        value: v,
                        heightOrThickness:
                            double.tryParse(heightCtrl.text.trim()) ?? 10.5,
                        x1: 0.12,
                        y1: 0.25,
                        x2: 0.85,
                        y2: 0.55,
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Add to QTO Sheet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _commitCanvasMeasurement(DrawingDocument doc) {
    if (_dragStartNorm == null || _dragEndNorm == null) return;
    final p1 = _dragStartNorm!;
    final p2 = _dragEndNorm!;
    final dxFt = (p2.dx - p1.dx).abs() * doc.plotWidthFt;
    final dyFt = (p2.dy - p1.dy).abs() * doc.plotDepthFt;

    double value;
    double ht;
    if (_isCountTool(_activeTool)) {
      value = 1;
      ht = _activeTool == TakeoffItemType.rccColumn ? 11.0 : 7.0;
    } else if (_isAreaTool(_activeTool)) {
      value = math.max(10, dxFt * dyFt);
      ht = _activeTool == TakeoffItemType.rccSlab ? 5.5 : 1.0;
    } else {
      value = math.max(2, math.sqrt(dxFt * dxFt + dyFt * dyFt));
      ht = 10.5;
    }

    widget.appState.addTakeoffMeasurement(
      doc.id,
      TakeoffMeasurement(
        id: 'tm-${DateTime.now().millisecondsSinceEpoch}',
        label: 'Marked ${_toolLabel(_activeTool)}',
        type: _activeTool,
        value: double.parse(value.toStringAsFixed(1)),
        heightOrThickness: ht,
        x1: p1.dx.clamp(0.02, 0.98),
        y1: p1.dy.clamp(0.02, 0.98),
        x2: p2.dx.clamp(0.02, 0.98),
        y2: p2.dy.clamp(0.02, 0.98),
      ),
    );
    setState(() {
      _dragStartNorm = null;
      _dragEndNorm = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.appState.activeDrawing;
    final qto = DrawingQtoEngine.calculateQto(
      doc: doc,
      rates: widget.appState.rateCard,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Easy 1-2-3 Step Guide Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0284C7), Color(0xFF7C3AED)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Asaan 3-Step Quantity Take-Off (${widget.appState.ratesMonthLabel} Live Rates)',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '1) DWG/PDF upload karein   2) Canvas par drag/tap se mark karein   3) Ready BOQ & Cost payein!',
                style: TextStyle(color: Colors.white70, fontSize: 11.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Drawing Selector + Import Action
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: doc.id,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Active DWG / DXF / PDF Drawing',
                          prefixIcon: Icon(Icons.layers_rounded),
                        ),
                        items: widget.appState.drawings
                            .map(
                              (d) => DropdownMenuItem(
                                value: d.id,
                                child: Text(
                                  '${d.format.name.toUpperCase()} • ${d.fileName}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          if (id != null) widget.appState.setActiveDrawing(id);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _openImportDrawingSheet,
                      icon: const Icon(Icons.upload_file, size: 18),
                      label: const Text('Import'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        doc.detectedVersion,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        '${doc.plotWidthFt.round()}\' x ${doc.plotDepthFt.round()}\' • ${doc.scaleLabel}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    ActionChip(
                      visualDensity: VisualDensity.compact,
                      avatar: const Icon(Icons.straighten, size: 14),
                      label: const Text(
                        'Calibrate Scale',
                        style: TextStyle(fontSize: 11),
                      ),
                      onPressed: () => _openScaleSheet(doc),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Interactive Takeoff Tool Selector
        Text(
          'Interactive Takeoff Canvas (Drag / Tap to Measure)',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: TakeoffItemType.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (_, idx) {
              final t = TakeoffItemType.values[idx];
              final selected = t == _activeTool;
              return ChoiceChip(
                label: Text(_toolLabel(t), style: const TextStyle(fontSize: 12)),
                selected: selected,
                selectedColor: _toolColor(t).withValues(alpha: 0.22),
                onSelected: (_) => setState(() => _activeTool = t),
              );
            },
          ),
        ),
        const SizedBox(height: 8),

        // Calibrated Blueprint Canvas
        LayoutBuilder(
          builder: (ctx, constraints) {
            final canvasWidth = constraints.maxWidth;
            const canvasHeight = 230.0;
            return GestureDetector(
              onTapDown: _isCountTool(_activeTool)
                  ? (details) {
                      final norm = Offset(
                        details.localPosition.dx / canvasWidth,
                        details.localPosition.dy / canvasHeight,
                      );
                      _dragStartNorm = norm;
                      _dragEndNorm = norm;
                      _commitCanvasMeasurement(doc);
                    }
                  : null,
              onPanStart: !_isCountTool(_activeTool)
                  ? (details) {
                      setState(() {
                        _dragStartNorm = Offset(
                          (details.localPosition.dx / canvasWidth).clamp(0, 1),
                          (details.localPosition.dy / canvasHeight).clamp(0, 1),
                        );
                        _dragEndNorm = _dragStartNorm;
                      });
                    }
                  : null,
              onPanUpdate: !_isCountTool(_activeTool)
                  ? (details) {
                      setState(() {
                        _dragEndNorm = Offset(
                          (details.localPosition.dx / canvasWidth).clamp(0, 1),
                          (details.localPosition.dy / canvasHeight).clamp(0, 1),
                        );
                      });
                    }
                  : null,
              onPanEnd: !_isCountTool(_activeTool)
                  ? (_) => _commitCanvasMeasurement(doc)
                  : null,
              child: Container(
                height: canvasHeight,
                width: canvasWidth,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryAmber, width: 1.4),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: CustomPaint(
                    painter: _QtoBlueprintPainter(
                      doc: doc,
                      dragStart: _dragStartNorm,
                      dragEnd: _dragEndNorm,
                      activeTool: _activeTool,
                      toolColor: _toolColor,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                'Layers: ${doc.detectedLayers.join(", ")}',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ),
            TextButton.icon(
              onPressed: () => _openManualAddSheet(doc),
              icon: const Icon(Icons.add_circle_outline, size: 16),
              label: const Text('Manual Entry'),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // QTO Summary Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.darkSlate, AppTheme.steelBlue],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Quantity Take-Off (QTO) Total',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () {
                      final csv = DrawingQtoEngine.exportBoqCsv(doc, qto);
                      Clipboard.setData(ClipboardData(text: csv));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('QTO BOQ CSV copied to clipboard!'),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.copy,
                      size: 14,
                      color: Color(0xFFFCD34D),
                    ),
                    label: const Text(
                      'Copy CSV',
                      style: TextStyle(color: Color(0xFFFCD34D), fontSize: 12),
                    ),
                  ),
                ],
              ),
              Text(
                PkrFormatter.compact(qto.totalEstimatedCost),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Masonry: ${qto.netBrickworkCft.round()} cft • RCC: ${qto.concreteVolumeCft.round()} cft • Plaster: ${qto.plasterAreaSqFt.round()} sq.ft',
                style: const TextStyle(color: Colors.white70, fontSize: 11.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // QTO BOQ Table
        Text(
          'Extracted BOQ Materials (Live PKR Rates)',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Card(
          child: Column(
            children: qto.rows
                .map(
                  (row) => ListTile(
                    dense: true,
                    title: Text(
                      row.item,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      '${row.quantityText} • ${row.basis}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: Text(
                      PkrFormatter.compact(row.estimatedCostPkr),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              widget.appState.addProject(
                name: 'QTO: ${doc.fileName}',
                location: 'Imported ${doc.format.name.toUpperCase()}',
                plotSizeLabel:
                    '${doc.plotWidthFt.round()}\'x${doc.plotDepthFt.round()}\'',
                coveredAreaSqFt: doc.plotWidthFt * doc.plotDepthFt,
                totalBudget: qto.totalEstimatedCost,
              );
              widget.onProjectCreated();
            },
            icon: const Icon(Icons.save_alt),
            label: const Text('Save QTO Estimate as Site Project'),
          ),
        ),
        const SizedBox(height: 16),

        // Marked Measurements List
        Text(
          'Takeoff Measurements (${doc.measurements.length})',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        ...doc.measurements.map(
          (m) => Card(
            child: ListTile(
              dense: true,
              leading: CircleAvatar(
                radius: 14,
                backgroundColor: _toolColor(m.type).withValues(alpha: 0.18),
                child: Icon(
                  Icons.square_foot,
                  size: 14,
                  color: _toolColor(m.type),
                ),
              ),
              title: Text(
                m.label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              subtitle: Text(
                '${m.value} ${m.unitLabel} • ${m.type == TakeoffItemType.rccSlab ? "${m.heightOrThickness}\" thick" : "${m.heightOrThickness} ft ht"}',
                style: const TextStyle(fontSize: 11),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, size: 18),
                onPressed: () =>
                    widget.appState.removeTakeoffMeasurement(doc.id, m.id),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QtoBlueprintPainter extends CustomPainter {
  final DrawingDocument doc;
  final Offset? dragStart;
  final Offset? dragEnd;
  final TakeoffItemType activeTool;
  final Color Function(TakeoffItemType) toolColor;

  const _QtoBlueprintPainter({
    required this.doc,
    required this.dragStart,
    required this.dragEnd,
    required this.activeTool,
    required this.toolColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // CAD Blueprint grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 0.7;
    for (double x = 0; x < size.width; x += 22) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Plot boundary outline
    final boundary = Rect.fromLTWH(
      size.width * 0.06,
      size.height * 0.08,
      size.width * 0.88,
      size.height * 0.82,
    );
    canvas.drawRect(
      boundary,
      Paint()
        ..color = Colors.cyanAccent.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Draw existing takeoff items
    for (final m in doc.measurements) {
      final p1 = Offset(m.x1 * size.width, m.y1 * size.height);
      final p2 = Offset(m.x2 * size.width, m.y2 * size.height);
      final color = toolColor(m.type);

      if (m.type == TakeoffItemType.rccSlab ||
          m.type == TakeoffItemType.floorTiles) {
        final rect = Rect.fromPoints(p1, p2);
        canvas.drawRect(rect, Paint()..color = color.withValues(alpha: 0.16));
        canvas.drawRect(
          rect,
          Paint()
            ..color = color.withValues(alpha: 0.7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3,
        );
      } else if (m.type == TakeoffItemType.rccColumn ||
          m.type == TakeoffItemType.door ||
          m.type == TakeoffItemType.window) {
        canvas.drawCircle(p1, 7, Paint()..color = color);
        canvas.drawCircle(
          p1,
          7,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      } else {
        canvas.drawLine(
          p1,
          p2,
          Paint()
            ..color = color
            ..strokeWidth = 3.0
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    // Live drag preview
    if (dragStart != null && dragEnd != null) {
      final s = Offset(dragStart!.dx * size.width, dragStart!.dy * size.height);
      final e = Offset(dragEnd!.dx * size.width, dragEnd!.dy * size.height);
      final c = toolColor(activeTool);
      if (activeTool == TakeoffItemType.rccSlab ||
          activeTool == TakeoffItemType.floorTiles) {
        canvas.drawRect(
          Rect.fromPoints(s, e),
          Paint()..color = c.withValues(alpha: 0.25),
        );
        canvas.drawRect(
          Rect.fromPoints(s, e),
          Paint()
            ..color = c
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      } else {
        canvas.drawLine(
          s,
          e,
          Paint()
            ..color = c
            ..strokeWidth = 3.5,
        );
      }
    }

    // Scale footer caption
    final tp = TextPainter(
      text: TextSpan(
        text:
            '${doc.format.name.toUpperCase()} CANVAS • ${doc.plotWidthFt.round()} ft × ${doc.plotDepthFt.round()} ft',
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(12, size.height - 18));
  }

  @override
  bool shouldRepaint(covariant _QtoBlueprintPainter oldDelegate) => true;
}
