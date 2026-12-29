import '../models/app_models.dart';

class BoqLineItem {
  final String name;
  final String quantityText;
  final String unitRateText;
  final double totalCost;
  final bool isFinishing;

  const BoqLineItem({
    required this.name,
    required this.quantityText,
    required this.unitRateText,
    required this.totalCost,
    this.isFinishing = false,
  });
}

class EstimateResult {
  final double coveredAreaSqFt;
  final double greyStructureCost;
  final double finishingCost;
  final double totalCost;
  final double costPerSqFt;
  final int cementBags;
  final int bricksCount;
  final double steelKg;
  final int sandCft;
  final int crushCft;
  final List<BoqLineItem> items;

  const EstimateResult({
    required this.coveredAreaSqFt,
    required this.greyStructureCost,
    required this.finishingCost,
    required this.totalCost,
    required this.costPerSqFt,
    required this.cementBags,
    required this.bricksCount,
    required this.steelKg,
    required this.sandCft,
    required this.crushCft,
    required this.items,
  });
}

class CalculatorEngine {
  static const Map<String, double> marlaPresetsSqFtPerFloor = {
    '3 Marla': 675,
    '5 Marla': 1020,
    '7 Marla': 1420,
    '10 Marla': 1950,
    '1 Kanal': 3400,
  };

  /// Computes covered area in sq. ft. based on ground footprint, floors & basement.
  static double computeCoveredArea({
    required double singleFloorSqFt,
    required int floors,
    required bool includeBasement,
    required bool includeMumty,
  }) {
    final upperFloorsFactor = floors <= 1 ? 1.0 : 1.0 + (floors - 1) * 0.88;
    double area = singleFloorSqFt * upperFloorsFactor;
    if (includeBasement) {
      area += singleFloorSqFt * 0.82;
    }
    if (includeMumty) {
      area += 160;
    }
    return area;
  }

  /// Pakistan standard thumb-rule BOQ calculation tuned for residential RCC houses.
  static EstimateResult calculate({
    required double coveredAreaSqFt,
    required bool includeFinishing,
    required ConstructionQuality quality,
    required MaterialRateCard rates,
  }) {
    final area = coveredAreaSqFt.clamp(200, 50000).toDouble();

    // Standard Pakistan residential construction material ratios per sq. ft.
    final cementBags = (area * 0.42).round();
    final bricksCount = (area * 28.5).round();
    final steelKg = area * 2.15;
    final sandCft = (area * 2.25).round();
    final crushCft = (area * 1.15).round();

    final cementCost = cementBags * rates.cementPerBag;
    final bricksCost = bricksCount * rates.brickPerUnit;
    final steelCost = steelKg * rates.steelPerKg;
    final sandCost = sandCft * rates.sandPerCft;
    final crushCost = crushCft * rates.crushPerCft;
    final laborCost = area * rates.laborGreyPerSqFt;
    // Plumbing conduits, electrical pipes, waterproofing, kassi/shuttering & misc
    final greyMiscCost = area * 340;

    final greyTotal =
        cementCost +
        bricksCost +
        steelCost +
        sandCost +
        crushCost +
        laborCost +
        greyMiscCost;

    final items = <BoqLineItem>[
      BoqLineItem(
        name: 'Cement (OPC / SRC)',
        quantityText: '$cementBags bags',
        unitRateText: 'Rs. ${rates.cementPerBag.round()}/bag',
        totalCost: cementCost,
      ),
      BoqLineItem(
        name: 'Awal Bricks (Eent)',
        quantityText: '$bricksCount pcs',
        unitRateText: 'Rs. ${rates.brickPerUnit.toStringAsFixed(1)}/brick',
        totalCost: bricksCost,
      ),
      BoqLineItem(
        name: 'Deformed Steel (Sariya 60 Grade)',
        quantityText:
            '${(steelKg / 1000).toStringAsFixed(2)} ton (${steelKg.round()} kg)',
        unitRateText: 'Rs. ${rates.steelPerKg.round()}/kg',
        totalCost: steelCost,
      ),
      BoqLineItem(
        name: 'Ravi / Chenab Sand (Rait)',
        quantityText: '$sandCft cft',
        unitRateText: 'Rs. ${rates.sandPerCft.round()}/cft',
        totalCost: sandCost,
      ),
      BoqLineItem(
        name: 'Margalla / Sargodha Crush (Bajri)',
        quantityText: '$crushCft cft',
        unitRateText: 'Rs. ${rates.crushPerCft.round()}/cft',
        totalCost: crushCost,
      ),
      BoqLineItem(
        name: 'Grey Structure Labor (Thekedar)',
        quantityText: '${area.round()} sq.ft',
        unitRateText: 'Rs. ${rates.laborGreyPerSqFt.round()}/sq.ft',
        totalCost: laborCost,
      ),
      BoqLineItem(
        name: 'Plumbing/Electric Conduits, Shuttering & Misc',
        quantityText: '${area.round()} sq.ft',
        unitRateText: 'Rs. 340/sq.ft',
        totalCost: greyMiscCost,
      ),
    ];

    double finishingTotal = 0;
    if (includeFinishing) {
      final finishRate = switch (quality) {
        ConstructionQuality.economy => rates.finishingEconomyPerSqFt,
        ConstructionQuality.standard => rates.finishingStandardPerSqFt,
        ConstructionQuality.premium => rates.finishingPremiumPerSqFt,
      };
      finishingTotal = area * finishRate;

      // Detailed finishing breakdown summing to 100% of finishingTotal
      final tilesFlooring = finishingTotal * 0.28;
      final woodworkDoors = finishingTotal * 0.22;
      final electricalSanitary = finishingTotal * 0.20;
      final paintCeiling = finishingTotal * 0.16;
      final aluminumKitchen = finishingTotal * 0.14;

      items.addAll([
        BoqLineItem(
          name: 'Tiles, Marble & Flooring',
          quantityText: '28% of finishing',
          unitRateText: quality.name.toUpperCase(),
          totalCost: tilesFlooring,
          isFinishing: true,
        ),
        BoqLineItem(
          name: 'Woodwork, Doors & Wardrobes',
          quantityText: '22% of finishing',
          unitRateText: quality.name.toUpperCase(),
          totalCost: woodworkDoors,
          isFinishing: true,
        ),
        BoqLineItem(
          name: 'Electrical Wires, Switches & Sanitary',
          quantityText: '20% of finishing',
          unitRateText: quality.name.toUpperCase(),
          totalCost: electricalSanitary,
          isFinishing: true,
        ),
        BoqLineItem(
          name: 'Paint, False Ceiling & Polish',
          quantityText: '16% of finishing',
          unitRateText: quality.name.toUpperCase(),
          totalCost: paintCeiling,
          isFinishing: true,
        ),
        BoqLineItem(
          name: 'Aluminum Windows, Glass & Kitchen',
          quantityText: '14% of finishing',
          unitRateText: quality.name.toUpperCase(),
          totalCost: aluminumKitchen,
          isFinishing: true,
        ),
      ]);
    }

    final total = greyTotal + finishingTotal;
    return EstimateResult(
      coveredAreaSqFt: area,
      greyStructureCost: greyTotal,
      finishingCost: finishingTotal,
      totalCost: total,
      costPerSqFt: total / area,
      cementBags: cementBags,
      bricksCount: bricksCount,
      steelKg: steelKg,
      sandCft: sandCft,
      crushCft: crushCft,
      items: items,
    );
  }
}
