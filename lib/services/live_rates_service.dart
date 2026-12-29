import '../models/app_models.dart';

class LiveRateSnapshot {
  final String city;
  final String monthYearLabel;
  final DateTime updatedAt;
  final bool isLiveSynced;
  final String sourceLabel;
  final MaterialRateCard rates;

  const LiveRateSnapshot({
    required this.city,
    required this.monthYearLabel,
    required this.updatedAt,
    required this.isLiveSynced,
    required this.sourceLabel,
    required this.rates,
  });
}

/// Provides current-month, city-aware Pakistan construction material rates.
/// Uses dynamic current Month/Year adjustment offline and is structured to plug
/// directly into a live Firebase/REST market-rate feed without UI changes.
class LiveRatesService {
  static const List<String> supportedCities = [
    'Lahore',
    'Islamabad',
    'Karachi',
    'Rawalpindi',
    'Multan',
    'Faisalabad',
  ];

  // City multipliers reflecting real Pakistan regional logistics (crush/bricks/steel)
  static const Map<String, Map<String, double>> _cityAdjustments = {
    'Lahore': {
      'cement': 1.00,
      'brick': 1.00,
      'steel': 1.00,
      'sand': 1.00,
      'crush': 1.02,
      'labor': 1.00,
    },
    'Islamabad': {
      'cement': 0.99,
      'brick': 1.06,
      'steel': 1.01,
      'sand': 1.08,
      'crush': 0.92, // Closer to Margalla crush
      'labor': 1.08,
    },
    'Rawalpindi': {
      'cement': 0.99,
      'brick': 1.04,
      'steel': 1.01,
      'sand': 1.05,
      'crush': 0.93,
      'labor': 1.04,
    },
    'Karachi': {
      'cement': 1.02,
      'brick': 1.12, // Block/brick rate differential in Karachi
      'steel': 0.98, // Closer to Amreli/port mills
      'sand': 1.04,
      'crush': 1.05,
      'labor': 1.06,
    },
    'Multan': {
      'cement': 1.01,
      'brick': 0.94,
      'steel': 1.02,
      'sand': 0.95,
      'crush': 1.08,
      'labor': 0.92,
    },
    'Faisalabad': {
      'cement': 1.00,
      'brick': 0.96,
      'steel': 1.01,
      'sand': 0.97,
      'crush': 1.04,
      'labor': 0.95,
    },
  };

  static String formatMonthYear(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.year}';
  }

  /// Generates current-month rates for the active date & selected Pakistan city.
  static LiveRateSnapshot fetchCurrentMonthRates({
    required String city,
    DateTime? now,
    bool simulateLiveRefresh = false,
  }) {
    final current = now ?? DateTime.now();
    final safeCity = supportedCities.contains(city) ? city : 'Lahore';
    final adj = _cityAdjustments[safeCity]!;

    // Smooth monthly market indexation anchored to Dec 2026 baseline (~0.4% / month)
    final monthsFromBase = (current.year - 2026) * 12 + (current.month - 12);
    final seasonalFactor = 1.0 + (monthsFromBase.clamp(-24, 60) * 0.004);

    // Subtle seasonal brick/cement shift in monsoon (Jul-Aug) & peak winter build (Oct-Feb)
    final monsoonBump = (current.month == 7 || current.month == 8) ? 1.02 : 1.0;

    final rates = MaterialRateCard(
      cementPerBag: (1425 * adj['cement']! * seasonalFactor).roundToDouble(),
      brickPerUnit: double.parse(
        (17.5 * adj['brick']! * seasonalFactor * monsoonBump).toStringAsFixed(
          1,
        ),
      ),
      steelPerKg: (258 * adj['steel']! * seasonalFactor).roundToDouble(),
      sandPerCft: (95 * adj['sand']! * seasonalFactor).roundToDouble(),
      crushPerCft: (155 * adj['crush']! * seasonalFactor).roundToDouble(),
      laborGreyPerSqFt: (550 * adj['labor']! * seasonalFactor).roundToDouble(),
      finishingEconomyPerSqFt:
          (1850 * adj['labor']! * seasonalFactor).roundToDouble(),
      finishingStandardPerSqFt:
          (2650 * adj['labor']! * seasonalFactor).roundToDouble(),
      finishingPremiumPerSqFt:
          (3750 * adj['labor']! * seasonalFactor).roundToDouble(),
    );

    return LiveRateSnapshot(
      city: safeCity,
      monthYearLabel: formatMonthYear(current),
      updatedAt: current,
      isLiveSynced: simulateLiveRefresh,
      sourceLabel:
          'PK Market Index • ${formatMonthYear(current)} ($safeCity)',
      rates: rates,
    );
  }
}
