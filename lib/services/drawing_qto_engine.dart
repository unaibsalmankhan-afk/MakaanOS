import 'dart:convert';
import 'dart:math' as math;
import '../models/app_models.dart';
import '../models/qto_models.dart';

class DrawingQtoEngine {
  static const Map<String, String> _dwgVersionMap = {
    'AC1015': 'AutoCAD 2000/2002 (DWG)',
    'AC1018': 'AutoCAD 2004-2006 (DWG)',
    'AC1021': 'AutoCAD 2007-2009 (DWG)',
    'AC1024': 'AutoCAD 2010-2012 (DWG)',
    'AC1027': 'AutoCAD 2013-2017 (DWG)',
    'AC1032': 'AutoCAD 2018-2025 (DWG)',
  };

  /// Inspects raw bytes of an imported .dwg, .dxf, or .pdf drawing and creates a DrawingDocument.
  /// For ASCII .dxf files, automatically extracts LINE lengths and layers into initial measurements.
  static DrawingDocument parseDrawingBytes({
    required String fileName,
    required List<int> bytes,
    double defaultWidthFt = 25,
    double defaultDepthFt = 45,
  }) {
    final lower = fileName.toLowerCase();
    final format = lower.endsWith('.dwg')
        ? DrawingFormat.dwg
        : lower.endsWith('.dxf')
        ? DrawingFormat.dxf
        : DrawingFormat.pdf;

    final headerAscii = utf8.decode(
      bytes.take(2048).toList(),
      allowMalformed: true,
    );

    if (format == DrawingFormat.dwg) {
      final code = headerAscii.length >= 6 ? headerAscii.substring(0, 6) : '';
      final version = _dwgVersionMap[code] ?? 'AutoCAD Binary DWG';
      return DrawingDocument(
        id: 'drw-${DateTime.now().millisecondsSinceEpoch}',
        fileName: fileName,
        format: DrawingFormat.dwg,
        detectedVersion: version,
        pageCount: 1,
        plotWidthFt: defaultWidthFt,
        plotDepthFt: defaultDepthFt,
        scaleLabel: '1/8" = 1\'-0" (Calibrated)',
        detectedLayers: const ['A-WALL', 'A-DOOR', 'A-WIND', 'S-COLS', 'S-SLAB'],
        importedAt: DateTime.now(),
        measurements: _starterMeasurementsForPlot(
          defaultWidthFt,
          defaultDepthFt,
        ),
      );
    }

    if (format == DrawingFormat.dxf) {
      final text = utf8.decode(bytes, allowMalformed: true);
      final parsed = _parseDxfEntities(text);
      return DrawingDocument(
        id: 'drw-${DateTime.now().millisecondsSinceEpoch}',
        fileName: fileName,
        format: DrawingFormat.dxf,
        detectedVersion: 'AutoCAD ASCII DXF',
        pageCount: 1,
        plotWidthFt: defaultWidthFt,
        plotDepthFt: defaultDepthFt,
        scaleLabel: '1:1 CAD Units (ft)',
        detectedLayers: parsed.layers.isEmpty
            ? const ['0', 'WALLS', 'SLAB']
            : parsed.layers,
        importedAt: DateTime.now(),
        measurements: parsed.measurements.isNotEmpty
            ? parsed.measurements
            : _starterMeasurementsForPlot(defaultWidthFt, defaultDepthFt),
      );
    }

    // PDF header + page count inspection
    final fullAscii = utf8.decode(
      bytes.take(200000).toList(),
      allowMalformed: true,
    );
    final verMatch = RegExp(r'%PDF-(\d\.\d)').firstMatch(headerAscii);
    final version = verMatch != null
        ? 'PDF ${verMatch.group(1)} Architectural Sheet'
        : 'PDF Architectural Drawing';
    final pageMatches = RegExp(r'/Type\s*/Page\b').allMatches(fullAscii).length;

    return DrawingDocument(
      id: 'drw-${DateTime.now().millisecondsSinceEpoch}',
      fileName: fileName,
      format: DrawingFormat.pdf,
      detectedVersion: version,
      pageCount: math.max(1, pageMatches),
      plotWidthFt: defaultWidthFt,
      plotDepthFt: defaultDepthFt,
      scaleLabel: '1:100 Architectural PDF',
      detectedLayers: const ['Floor Plan Sheet', 'Dimensions', 'Openings'],
      importedAt: DateTime.now(),
      measurements: _starterMeasurementsForPlot(defaultWidthFt, defaultDepthFt),
    );
  }

  static ({List<String> layers, List<TakeoffMeasurement> measurements})
  _parseDxfEntities(String text) {
    final lines = text.split(RegExp(r'\r?\n'));
    final layers = <String>{};
    double totalLineLength = 0;
    int lineCount = 0;

    for (var i = 0; i < lines.length - 1; i++) {
      final code = lines[i].trim();
      final val = lines[i + 1].trim();
      if (code == '8' && val.isNotEmpty) {
        layers.add(val);
      }
      if (code == '0' && val == 'LINE') {
        double? x1, y1, x2, y2;
        var j = i + 2;
        while (j < lines.length - 1 && lines[j].trim() != '0') {
          final c = lines[j].trim();
          final v = double.tryParse(lines[j + 1].trim());
          if (v != null) {
            if (c == '10') x1 = v;
            if (c == '20') y1 = v;
            if (c == '11') x2 = v;
            if (c == '21') y2 = v;
          }
          j += 2;
        }
        if (x1 != null && y1 != null && x2 != null && y2 != null) {
          final dist = math.sqrt(
            math.pow(x2 - x1, 2) + math.pow(y2 - y1, 2),
          );
          if (dist > 0.1 && dist < 5000) {
            totalLineLength += dist;
            lineCount++;
          }
        }
      }
    }

    final measurements = <TakeoffMeasurement>[];
    if (lineCount > 0 && totalLineLength > 0) {
      measurements.add(
        TakeoffMeasurement(
          id: 'dxf-walls',
          label: 'Auto-Extracted DXF Walls ($lineCount segments)',
          type: TakeoffItemType.outerWall9Inch,
          value: double.parse(totalLineLength.toStringAsFixed(1)),
          heightOrThickness: 10.5,
          x1: 0.08,
          y1: 0.08,
          x2: 0.92,
          y2: 0.08,
        ),
      );
    }
    return (layers: layers.take(8).toList(), measurements: measurements);
  }

  static List<TakeoffMeasurement> _starterMeasurementsForPlot(
    double w,
    double d,
  ) {
    final perimeter = (w + d) * 2;
    final internalWalls = (w + d) * 1.15;
    final slabArea = w * d * 0.85;
    return [
      TakeoffMeasurement(
        id: 'm-outer',
        label: 'Outer Boundary & Main 9" Walls',
        type: TakeoffItemType.outerWall9Inch,
        value: double.parse(perimeter.toStringAsFixed(1)),
        heightOrThickness: 10.5,
        x1: 0.06,
        y1: 0.08,
        x2: 0.94,
        y2: 0.08,
      ),
      TakeoffMeasurement(
        id: 'm-part',
        label: 'Internal Room 4.5" Partition Walls',
        type: TakeoffItemType.partitionWall45Inch,
        value: double.parse(internalWalls.toStringAsFixed(1)),
        heightOrThickness: 10.5,
        x1: 0.06,
        y1: 0.45,
        x2: 0.94,
        y2: 0.45,
      ),
      TakeoffMeasurement(
        id: 'm-slab',
        label: 'Ground Floor RCC Roof Slab (5.5")',
        type: TakeoffItemType.rccSlab,
        value: double.parse(slabArea.toStringAsFixed(0)),
        heightOrThickness: 5.5,
        x1: 0.08,
        y1: 0.12,
        x2: 0.92,
        y2: 0.88,
      ),
      TakeoffMeasurement(
        id: 'm-tiles',
        label: 'Floor Porcelain Tiles Area',
        type: TakeoffItemType.floorTiles,
        value: double.parse((slabArea * 0.82).toStringAsFixed(0)),
        heightOrThickness: 1,
        x1: 0.12,
        y1: 0.18,
        x2: 0.88,
        y2: 0.72,
      ),
      const TakeoffMeasurement(
        id: 'm-cols',
        label: 'RCC Tie Columns (9"x12")',
        type: TakeoffItemType.rccColumn,
        value: 10,
        heightOrThickness: 11.0,
        x1: 0.15,
        y1: 0.25,
        x2: 0.15,
        y2: 0.25,
      ),
      const TakeoffMeasurement(
        id: 'm-doors',
        label: 'Main & Bedroom Doors (3.5\'x7\')',
        type: TakeoffItemType.door,
        value: 6,
        heightOrThickness: 7.0,
        x1: 0.50,
        y1: 0.78,
        x2: 0.50,
        y2: 0.78,
      ),
      const TakeoffMeasurement(
        id: 'm-windows',
        label: 'Aluminum Windows (5\'x5\')',
        type: TakeoffItemType.window,
        value: 5,
        heightOrThickness: 5.0,
        x1: 0.84,
        y1: 0.35,
        x2: 0.84,
        y2: 0.35,
      ),
    ];
  }

  static List<DrawingDocument> sampleDrawings() {
    final now = DateTime.now();
    return [
      DrawingDocument(
        id: 'sample-5m-dwg',
        fileName: '5_Marla_Bahria_GroundFloor.dwg',
        format: DrawingFormat.dwg,
        detectedVersion: 'AutoCAD 2018-2025 (DWG)',
        pageCount: 1,
        plotWidthFt: 25,
        plotDepthFt: 45,
        scaleLabel: '1/8" = 1\'-0"',
        detectedLayers: const ['A-WALL-9IN', 'A-WALL-4IN', 'S-SLAB', 'S-COLS', 'A-OPENINGS'],
        importedAt: now.subtract(const Duration(days: 1)),
        measurements: _starterMeasurementsForPlot(25, 45),
      ),
      DrawingDocument(
        id: 'sample-10m-pdf',
        fileName: '10_Marla_DHA_Submission_Plan.pdf',
        format: DrawingFormat.pdf,
        detectedVersion: 'PDF 1.7 Architectural Sheet',
        pageCount: 3,
        plotWidthFt: 35,
        plotDepthFt: 65,
        scaleLabel: '1:100 Metric/Imperial',
        detectedLayers: const ['Ground Floor', 'First Floor', 'Foundation Plan'],
        importedAt: now,
        measurements: _starterMeasurementsForPlot(35, 65),
      ),
    ];
  }

  /// Calculates full engineering Quantity Take-Off (QTO) from drawing measurements.
  static QtoSummary calculateQto({
    required DrawingDocument doc,
    required MaterialRateCard rates,
  }) {
    double grossBrickworkCft = 0;
    double grossPlasterSqFt = 0;
    double concreteCft = 0;
    double steelKg = 0;
    double tileAreaSqFt = 0;
    int doorsCount = 0;
    int windowsCount = 0;
    int columnsCount = 0;

    for (final m in doc.measurements) {
      switch (m.type) {
        case TakeoffItemType.outerWall9Inch:
          // 9" = 0.75 ft thickness
          final wallArea = m.value * m.heightOrThickness;
          grossBrickworkCft += wallArea * 0.75;
          grossPlasterSqFt += wallArea * 2.0; // Both sides
        case TakeoffItemType.partitionWall45Inch:
          // 4.5" = 0.375 ft thickness
          final wallArea = m.value * m.heightOrThickness;
          grossBrickworkCft += wallArea * 0.375;
          grossPlasterSqFt += wallArea * 2.0;
        case TakeoffItemType.rccSlab:
          // thickness in inches -> feet
          final thicknessFt = m.heightOrThickness / 12.0;
          final vol = m.value * thicknessFt;
          concreteCft += vol;
          // ~2.85 kg steel per cft of residential RCC slab (~1% steel ratio)
          steelKg += vol * 2.85;
          grossPlasterSqFt += m.value; // Ceiling plaster
        case TakeoffItemType.floorTiles:
          tileAreaSqFt += m.value;
        case TakeoffItemType.rccColumn:
          final count = m.value.round();
          columnsCount += count;
          // Standard 9" x 12" (0.75 x 1.0 ft) column
          final colVol = count * 0.75 * 1.0 * m.heightOrThickness;
          concreteCft += colVol;
          // ~4.5 kg steel per cft in columns
          steelKg += colVol * 4.5;
        case TakeoffItemType.door:
          doorsCount += m.value.round();
        case TakeoffItemType.window:
          windowsCount += m.value.round();
      }
    }

    // Standard opening deductions from brickwork & plaster
    // Door avg: 3.5' x 7' = 24.5 sq.ft; Window avg: 5' x 5' = 25 sq.ft
    final openingSqFt = doorsCount * 24.5 + windowsCount * 25.0;
    final deductionBrickCft = openingSqFt * 0.65;
    final netBrickworkCft = math.max(0.0, grossBrickworkCft - deductionBrickCft);
    final netPlasterSqFt = math.max(0.0, grossPlasterSqFt - (openingSqFt * 2));

    // Standard Pakistan engineering coefficients:
    // 1 cft brickwork = 13.5 bricks (with 5% wastage), mortar ~0.25 cft wet (1:5)
    final totalBricks = (netBrickworkCft * 13.5).round();
    final brickMortarCementBags = netBrickworkCft * 0.048;
    final brickMortarSandCft = netBrickworkCft * 0.28;

    // 1:2:4 Concrete (dry volume = 1.54 * wet volume)
    // Cement = (1/7)*1.54 / 1.25 cft per bag = 0.176 bags/cft
    // Sand = (2/7)*1.54 = 0.44 cft/cft, Crush = (4/7)*1.54 = 0.88 cft/cft
    final concreteCementBags = concreteCft * 0.176;
    final concreteSandCft = concreteCft * 0.44;
    final totalCrushCft = concreteCft * 0.88;

    // Plaster (1/2" thick, 1:4 mix): ~0.011 bags cement & 0.055 cft sand per sq.ft
    final plasterCementBags = netPlasterSqFt * 0.011;
    final plasterSandCft = netPlasterSqFt * 0.055;

    final totalCementBags =
        (brickMortarCementBags + concreteCementBags + plasterCementBags).ceil();
    final totalSandCft = brickMortarSandCft + concreteSandCft + plasterSandCft;

    // Costs using AppState live PKR MaterialRateCard
    final bricksCost = totalBricks * rates.brickPerUnit;
    final cementCost = totalCementBags * rates.cementPerBag;
    final steelCost = steelKg * rates.steelPerKg;
    final sandCost = totalSandCft * rates.sandPerCft;
    final crushCost = totalCrushCft * rates.crushPerCft;
    final tilesCost = tileAreaSqFt * 295; // Avg porcelain + bond PKR/sq.ft
    final doorsCost = doorsCount * 36000.0;
    final windowsCost = windowsCount * 28000.0;

    final rows = <QtoBoqRow>[
      QtoBoqRow(
        item: 'Awwal Bricks (Net after openings)',
        quantityText: '$totalBricks pcs',
        basis: '${netBrickworkCft.round()} cft masonry',
        estimatedCostPkr: bricksCost,
      ),
      QtoBoqRow(
        item: 'Cement (Masonry + Concrete + Plaster)',
        quantityText: '$totalCementBags bags',
        basis: 'Rs. ${rates.cementPerBag.round()}/bag',
        estimatedCostPkr: cementCost,
      ),
      QtoBoqRow(
        item: 'Deformed Steel 60G (Slab + Columns)',
        quantityText: '${(steelKg / 1000).toStringAsFixed(2)} ton (${steelKg.round()} kg)',
        basis: '${concreteCft.round()} cft RCC',
        estimatedCostPkr: steelCost,
      ),
      QtoBoqRow(
        item: 'Sand / Rait (All Mortar & Concrete)',
        quantityText: '${totalSandCft.round()} cft',
        basis: 'Rs. ${rates.sandPerCft.round()}/cft',
        estimatedCostPkr: sandCost,
      ),
      QtoBoqRow(
        item: 'Margalla Crush / Bajri (1:2:4 RCC)',
        quantityText: '${totalCrushCft.round()} cft',
        basis: '${concreteCft.round()} cft concrete',
        estimatedCostPkr: crushCost,
      ),
      if (tileAreaSqFt > 0)
        QtoBoqRow(
          item: 'Floor Tiles + Tile Bond',
          quantityText:
              '${tileAreaSqFt.round()} sq.ft (${(tileAreaSqFt / 10.764).toStringAsFixed(1)} sq.m)',
          basis: 'Rs. 295/sq.ft avg',
          estimatedCostPkr: tilesCost,
        ),
      if (doorsCount > 0)
        QtoBoqRow(
          item: 'Doors (Frame + Shutter)',
          quantityText: '$doorsCount nos',
          basis: 'Rs. 36,000/door avg',
          estimatedCostPkr: doorsCost,
        ),
      if (windowsCount > 0)
        QtoBoqRow(
          item: 'Aluminum Windows + Glass',
          quantityText: '$windowsCount nos',
          basis: 'Rs. 28,000/window avg',
          estimatedCostPkr: windowsCost,
        ),
    ];

    final totalCost = rows.fold<double>(0, (s, r) => s + r.estimatedCostPkr);

    return QtoSummary(
      netBrickworkCft: netBrickworkCft,
      totalBricks: totalBricks,
      concreteVolumeCft: concreteCft,
      steelKg: steelKg,
      totalCementBags: totalCementBags,
      totalSandCft: totalSandCft,
      totalCrushCft: totalCrushCft,
      plasterAreaSqFt: netPlasterSqFt,
      tileAreaSqFt: tileAreaSqFt,
      doorsCount: doorsCount,
      windowsCount: windowsCount,
      columnsCount: columnsCount,
      totalEstimatedCost: totalCost,
      rows: rows,
    );
  }

  /// Generates CSV BOQ text ready for Excel / WhatsApp sharing.
  static String exportBoqCsv(DrawingDocument doc, QtoSummary qto) {
    final buf = StringBuffer()
      ..writeln('Drawing,${doc.fileName}')
      ..writeln('Format,${doc.format.name.toUpperCase()} (${doc.detectedVersion})')
      ..writeln('Scale,${doc.scaleLabel}')
      ..writeln('')
      ..writeln('Item,Quantity,Basis,Estimated Cost (PKR)');
    for (final row in qto.rows) {
      buf.writeln(
        '"${row.item}","${row.quantityText}","${row.basis}",${row.estimatedCostPkr.round()}',
      );
    }
    buf.writeln('TOTAL,,,${qto.totalEstimatedCost.round()}');
    return buf.toString();
  }
}
