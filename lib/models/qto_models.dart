enum DrawingFormat { dwg, dxf, pdf }

enum TakeoffItemType {
  outerWall9Inch,
  partitionWall45Inch,
  rccSlab,
  floorTiles,
  rccColumn,
  door,
  window,
}

class DrawingDocument {
  final String id;
  final String fileName;
  final DrawingFormat format;
  final String detectedVersion;
  final int pageCount;
  final double plotWidthFt;
  final double plotDepthFt;
  final String scaleLabel;
  final List<String> detectedLayers;
  final DateTime importedAt;
  final List<TakeoffMeasurement> measurements;

  const DrawingDocument({
    required this.id,
    required this.fileName,
    required this.format,
    required this.detectedVersion,
    required this.pageCount,
    required this.plotWidthFt,
    required this.plotDepthFt,
    required this.scaleLabel,
    required this.detectedLayers,
    required this.importedAt,
    required this.measurements,
  });

  DrawingDocument copyWith({
    double? plotWidthFt,
    double? plotDepthFt,
    String? scaleLabel,
    List<TakeoffMeasurement>? measurements,
  }) {
    return DrawingDocument(
      id: id,
      fileName: fileName,
      format: format,
      detectedVersion: detectedVersion,
      pageCount: pageCount,
      plotWidthFt: plotWidthFt ?? this.plotWidthFt,
      plotDepthFt: plotDepthFt ?? this.plotDepthFt,
      scaleLabel: scaleLabel ?? this.scaleLabel,
      detectedLayers: detectedLayers,
      importedAt: importedAt,
      measurements: measurements ?? this.measurements,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fileName': fileName,
    'format': format.name,
    'detectedVersion': detectedVersion,
    'pageCount': pageCount,
    'plotWidthFt': plotWidthFt,
    'plotDepthFt': plotDepthFt,
    'scaleLabel': scaleLabel,
    'detectedLayers': detectedLayers,
    'importedAt': importedAt.toIso8601String(),
    'measurements': measurements.map((m) => m.toJson()).toList(),
  };

  factory DrawingDocument.fromJson(Map<String, dynamic> json) {
    return DrawingDocument(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      format: DrawingFormat.values.firstWhere(
        (f) => f.name == json['format'],
        orElse: () => DrawingFormat.pdf,
      ),
      detectedVersion: json['detectedVersion'] as String? ?? 'Standard',
      pageCount: (json['pageCount'] as num?)?.toInt() ?? 1,
      plotWidthFt: (json['plotWidthFt'] as num?)?.toDouble() ?? 25,
      plotDepthFt: (json['plotDepthFt'] as num?)?.toDouble() ?? 45,
      scaleLabel: json['scaleLabel'] as String? ?? '1/8" = 1\'-0"',
      detectedLayers: (json['detectedLayers'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      importedAt:
          DateTime.tryParse(json['importedAt'] as String? ?? '') ??
          DateTime.now(),
      measurements: (json['measurements'] as List<dynamic>? ?? [])
          .map((m) => TakeoffMeasurement.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }
}

class TakeoffMeasurement {
  final String id;
  final String label;
  final TakeoffItemType type;

  /// Linear length (ft) for walls, Area (sq.ft.) for slabs/tiles, or Count for columns/doors/windows.
  final double value;

  /// Wall height in ft (default 10.5 ft), slab thickness in inches (default 5.5 in), or column height in ft.
  final double heightOrThickness;

  /// Optional normalized canvas coordinates (0..1) for drawing overlay rendering.
  final double x1;
  final double y1;
  final double x2;
  final double y2;

  const TakeoffMeasurement({
    required this.id,
    required this.label,
    required this.type,
    required this.value,
    required this.heightOrThickness,
    this.x1 = 0.1,
    this.y1 = 0.1,
    this.x2 = 0.9,
    this.y2 = 0.1,
  });

  String get unitLabel => switch (type) {
    TakeoffItemType.outerWall9Inch || TakeoffItemType.partitionWall45Inch => 'rft',
    TakeoffItemType.rccSlab || TakeoffItemType.floorTiles => 'sq.ft',
    TakeoffItemType.rccColumn ||
    TakeoffItemType.door ||
    TakeoffItemType.window => 'nos',
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'type': type.name,
    'value': value,
    'heightOrThickness': heightOrThickness,
    'x1': x1,
    'y1': y1,
    'x2': x2,
    'y2': y2,
  };

  factory TakeoffMeasurement.fromJson(Map<String, dynamic> json) {
    return TakeoffMeasurement(
      id: json['id'] as String,
      label: json['label'] as String,
      type: TakeoffItemType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => TakeoffItemType.outerWall9Inch,
      ),
      value: (json['value'] as num).toDouble(),
      heightOrThickness: (json['heightOrThickness'] as num?)?.toDouble() ?? 10.5,
      x1: (json['x1'] as num?)?.toDouble() ?? 0.1,
      y1: (json['y1'] as num?)?.toDouble() ?? 0.1,
      x2: (json['x2'] as num?)?.toDouble() ?? 0.9,
      y2: (json['y2'] as num?)?.toDouble() ?? 0.1,
    );
  }
}

class QtoBoqRow {
  final String item;
  final String quantityText;
  final String basis;
  final double estimatedCostPkr;

  const QtoBoqRow({
    required this.item,
    required this.quantityText,
    required this.basis,
    required this.estimatedCostPkr,
  });
}

class QtoSummary {
  final double netBrickworkCft;
  final int totalBricks;
  final double concreteVolumeCft;
  final double steelKg;
  final int totalCementBags;
  final double totalSandCft;
  final double totalCrushCft;
  final double plasterAreaSqFt;
  final double tileAreaSqFt;
  final int doorsCount;
  final int windowsCount;
  final int columnsCount;
  final double totalEstimatedCost;
  final List<QtoBoqRow> rows;

  const QtoSummary({
    required this.netBrickworkCft,
    required this.totalBricks,
    required this.concreteVolumeCft,
    required this.steelKg,
    required this.totalCementBags,
    required this.totalSandCft,
    required this.totalCrushCft,
    required this.plasterAreaSqFt,
    required this.tileAreaSqFt,
    required this.doorsCount,
    required this.windowsCount,
    required this.columnsCount,
    required this.totalEstimatedCost,
    required this.rows,
  });
}
