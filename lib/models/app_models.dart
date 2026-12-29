enum UserRole { client, contractor }

enum AttendanceStatus { present, halfDay, absent }

enum ConstructionQuality { economy, standard, premium }

class MaterialRateCard {
  final double cementPerBag;
  final double brickPerUnit;
  final double steelPerKg;
  final double sandPerCft;
  final double crushPerCft;
  final double laborGreyPerSqFt;
  final double finishingEconomyPerSqFt;
  final double finishingStandardPerSqFt;
  final double finishingPremiumPerSqFt;

  const MaterialRateCard({
    this.cementPerBag = 1420,
    this.brickPerUnit = 17.5,
    this.steelPerKg = 258,
    this.sandPerCft = 95,
    this.crushPerCft = 155,
    this.laborGreyPerSqFt = 550,
    this.finishingEconomyPerSqFt = 1850,
    this.finishingStandardPerSqFt = 2650,
    this.finishingPremiumPerSqFt = 3750,
  });

  MaterialRateCard copyWith({
    double? cementPerBag,
    double? brickPerUnit,
    double? steelPerKg,
    double? sandPerCft,
    double? crushPerCft,
    double? laborGreyPerSqFt,
    double? finishingEconomyPerSqFt,
    double? finishingStandardPerSqFt,
    double? finishingPremiumPerSqFt,
  }) {
    return MaterialRateCard(
      cementPerBag: cementPerBag ?? this.cementPerBag,
      brickPerUnit: brickPerUnit ?? this.brickPerUnit,
      steelPerKg: steelPerKg ?? this.steelPerKg,
      sandPerCft: sandPerCft ?? this.sandPerCft,
      crushPerCft: crushPerCft ?? this.crushPerCft,
      laborGreyPerSqFt: laborGreyPerSqFt ?? this.laborGreyPerSqFt,
      finishingEconomyPerSqFt:
          finishingEconomyPerSqFt ?? this.finishingEconomyPerSqFt,
      finishingStandardPerSqFt:
          finishingStandardPerSqFt ?? this.finishingStandardPerSqFt,
      finishingPremiumPerSqFt:
          finishingPremiumPerSqFt ?? this.finishingPremiumPerSqFt,
    );
  }

  Map<String, dynamic> toJson() => {
    'cementPerBag': cementPerBag,
    'brickPerUnit': brickPerUnit,
    'steelPerKg': steelPerKg,
    'sandPerCft': sandPerCft,
    'crushPerCft': crushPerCft,
    'laborGreyPerSqFt': laborGreyPerSqFt,
    'finishingEconomyPerSqFt': finishingEconomyPerSqFt,
    'finishingStandardPerSqFt': finishingStandardPerSqFt,
    'finishingPremiumPerSqFt': finishingPremiumPerSqFt,
  };

  factory MaterialRateCard.fromJson(Map<String, dynamic> json) {
    return MaterialRateCard(
      cementPerBag: (json['cementPerBag'] as num?)?.toDouble() ?? 1420,
      brickPerUnit: (json['brickPerUnit'] as num?)?.toDouble() ?? 17.5,
      steelPerKg: (json['steelPerKg'] as num?)?.toDouble() ?? 258,
      sandPerCft: (json['sandPerCft'] as num?)?.toDouble() ?? 95,
      crushPerCft: (json['crushPerCft'] as num?)?.toDouble() ?? 155,
      laborGreyPerSqFt: (json['laborGreyPerSqFt'] as num?)?.toDouble() ?? 550,
      finishingEconomyPerSqFt:
          (json['finishingEconomyPerSqFt'] as num?)?.toDouble() ?? 1850,
      finishingStandardPerSqFt:
          (json['finishingStandardPerSqFt'] as num?)?.toDouble() ?? 2650,
      finishingPremiumPerSqFt:
          (json['finishingPremiumPerSqFt'] as num?)?.toDouble() ?? 3750,
    );
  }
}

class ExpenseItem {
  final String id;
  final String title;
  final String category; // Material, Labor, Contractor, Design, Transport
  final double amount;
  final DateTime date;
  final bool isPaid;
  final String vendor;

  const ExpenseItem({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.isPaid,
    required this.vendor,
  });

  ExpenseItem copyWith({bool? isPaid}) => ExpenseItem(
    id: id,
    title: title,
    category: category,
    amount: amount,
    date: date,
    isPaid: isPaid ?? this.isPaid,
    vendor: vendor,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'amount': amount,
    'date': date.toIso8601String(),
    'isPaid': isPaid,
    'vendor': vendor,
  };

  factory ExpenseItem.fromJson(Map<String, dynamic> json) => ExpenseItem(
    id: json['id'] as String,
    title: json['title'] as String,
    category: json['category'] as String,
    amount: (json['amount'] as num).toDouble(),
    date: DateTime.parse(json['date'] as String),
    isPaid: json['isPaid'] as bool? ?? true,
    vendor: json['vendor'] as String? ?? '',
  );
}

class LaborWorker {
  final String id;
  final String name;
  final String role; // Mistri, Mazdoor, Electrician, Plumber, Steel Fixer
  final double dailyWage;
  final AttendanceStatus todayStatus;
  final int daysWorkedThisMonth;

  const LaborWorker({
    required this.id,
    required this.name,
    required this.role,
    required this.dailyWage,
    required this.todayStatus,
    required this.daysWorkedThisMonth,
  });

  double get payableEstimate {
    final todayFactor = switch (todayStatus) {
      AttendanceStatus.present => 1.0,
      AttendanceStatus.halfDay => 0.5,
      AttendanceStatus.absent => 0.0,
    };
    return (daysWorkedThisMonth + todayFactor) * dailyWage;
  }

  LaborWorker copyWith({
    AttendanceStatus? todayStatus,
    int? daysWorkedThisMonth,
  }) => LaborWorker(
    id: id,
    name: name,
    role: role,
    dailyWage: dailyWage,
    todayStatus: todayStatus ?? this.todayStatus,
    daysWorkedThisMonth: daysWorkedThisMonth ?? this.daysWorkedThisMonth,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role,
    'dailyWage': dailyWage,
    'todayStatus': todayStatus.name,
    'daysWorkedThisMonth': daysWorkedThisMonth,
  };

  factory LaborWorker.fromJson(Map<String, dynamic> json) => LaborWorker(
    id: json['id'] as String,
    name: json['name'] as String,
    role: json['role'] as String,
    dailyWage: (json['dailyWage'] as num).toDouble(),
    todayStatus: AttendanceStatus.values.firstWhere(
      (e) => e.name == json['todayStatus'],
      orElse: () => AttendanceStatus.present,
    ),
    daysWorkedThisMonth: (json['daysWorkedThisMonth'] as num?)?.toInt() ?? 0,
  );
}

class DailySiteLog {
  final String id;
  final DateTime date;
  final String stage;
  final String note;
  final int workersPresent;

  const DailySiteLog({
    required this.id,
    required this.date,
    required this.stage,
    required this.note,
    required this.workersPresent,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'stage': stage,
    'note': note,
    'workersPresent': workersPresent,
  };

  factory DailySiteLog.fromJson(Map<String, dynamic> json) => DailySiteLog(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    stage: json['stage'] as String,
    note: json['note'] as String,
    workersPresent: (json['workersPresent'] as num?)?.toInt() ?? 0,
  );
}

class ConstructionProject {
  final String id;
  final String name;
  final String location;
  final String plotSizeLabel;
  final double coveredAreaSqFt;
  final double totalBudget;
  final double progressPercent; // 0..100
  final String currentStage;
  final List<ExpenseItem> expenses;
  final List<LaborWorker> workers;
  final List<DailySiteLog> logs;

  const ConstructionProject({
    required this.id,
    required this.name,
    required this.location,
    required this.plotSizeLabel,
    required this.coveredAreaSqFt,
    required this.totalBudget,
    required this.progressPercent,
    required this.currentStage,
    required this.expenses,
    required this.workers,
    required this.logs,
  });

  double get totalSpent =>
      expenses.fold(0, (sum, item) => sum + item.amount);

  double get paidSpent => expenses
      .where((e) => e.isPaid)
      .fold(0, (sum, item) => sum + item.amount);

  double get pendingDues => expenses
      .where((e) => !e.isPaid)
      .fold(0, (sum, item) => sum + item.amount);

  double get remainingBudget => totalBudget - totalSpent;

  ConstructionProject copyWith({
    double? progressPercent,
    String? currentStage,
    List<ExpenseItem>? expenses,
    List<LaborWorker>? workers,
    List<DailySiteLog>? logs,
  }) {
    return ConstructionProject(
      id: id,
      name: name,
      location: location,
      plotSizeLabel: plotSizeLabel,
      coveredAreaSqFt: coveredAreaSqFt,
      totalBudget: totalBudget,
      progressPercent: progressPercent ?? this.progressPercent,
      currentStage: currentStage ?? this.currentStage,
      expenses: expenses ?? this.expenses,
      workers: workers ?? this.workers,
      logs: logs ?? this.logs,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'location': location,
    'plotSizeLabel': plotSizeLabel,
    'coveredAreaSqFt': coveredAreaSqFt,
    'totalBudget': totalBudget,
    'progressPercent': progressPercent,
    'currentStage': currentStage,
    'expenses': expenses.map((e) => e.toJson()).toList(),
    'workers': workers.map((w) => w.toJson()).toList(),
    'logs': logs.map((l) => l.toJson()).toList(),
  };

  factory ConstructionProject.fromJson(Map<String, dynamic> json) {
    return ConstructionProject(
      id: json['id'] as String,
      name: json['name'] as String,
      location: json['location'] as String,
      plotSizeLabel: json['plotSizeLabel'] as String,
      coveredAreaSqFt: (json['coveredAreaSqFt'] as num).toDouble(),
      totalBudget: (json['totalBudget'] as num).toDouble(),
      progressPercent: (json['progressPercent'] as num).toDouble(),
      currentStage: json['currentStage'] as String,
      expenses: (json['expenses'] as List<dynamic>? ?? [])
          .map((e) => ExpenseItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      workers: (json['workers'] as List<dynamic>? ?? [])
          .map((w) => LaborWorker.fromJson(w as Map<String, dynamic>))
          .toList(),
      logs: (json['logs'] as List<dynamic>? ?? [])
          .map((l) => DailySiteLog.fromJson(l as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MarketplaceListing {
  final String id;
  final String name;
  final bool isMaterial; // false = Service Provider, true = Material Supplier
  final String category;
  final String city;
  final String rateLabel;
  final double rating;
  final int reviewsCount;
  final bool verified;
  final String phone;
  final String description;
  final int experienceYears;

  const MarketplaceListing({
    required this.id,
    required this.name,
    required this.isMaterial,
    required this.category,
    required this.city,
    required this.rateLabel,
    required this.rating,
    required this.reviewsCount,
    required this.verified,
    required this.phone,
    required this.description,
    required this.experienceYears,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'isMaterial': isMaterial,
    'category': category,
    'city': city,
    'rateLabel': rateLabel,
    'rating': rating,
    'reviewsCount': reviewsCount,
    'verified': verified,
    'phone': phone,
    'description': description,
    'experienceYears': experienceYears,
  };

  factory MarketplaceListing.fromJson(Map<String, dynamic> json) {
    return MarketplaceListing(
      id: json['id'] as String,
      name: json['name'] as String,
      isMaterial: json['isMaterial'] as bool? ?? false,
      category: json['category'] as String,
      city: json['city'] as String,
      rateLabel: json['rateLabel'] as String,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      reviewsCount: (json['reviewsCount'] as num?)?.toInt() ?? 0,
      verified: json['verified'] as bool? ?? false,
      phone: json['phone'] as String? ?? '',
      description: json['description'] as String? ?? '',
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 5,
    );
  }
}

class QuoteRequest {
  final String id;
  final String listingName;
  final String category;
  final String city;
  final String clientNote;
  final DateTime createdAt;
  final String status; // Sent, Quoted, Accepted

  const QuoteRequest({
    required this.id,
    required this.listingName,
    required this.category,
    required this.city,
    required this.clientNote,
    required this.createdAt,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'listingName': listingName,
    'category': category,
    'city': city,
    'clientNote': clientNote,
    'createdAt': createdAt.toIso8601String(),
    'status': status,
  };

  factory QuoteRequest.fromJson(Map<String, dynamic> json) => QuoteRequest(
    id: json['id'] as String,
    listingName: json['listingName'] as String,
    category: json['category'] as String,
    city: json['city'] as String,
    clientNote: json['clientNote'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    status: json['status'] as String? ?? 'Sent',
  );
}

class FloorRoomRect {
  final String label;
  final String sizeText;
  final double left; // normalized 0..1
  final double top;
  final double width;
  final double height;
  final int colorHex;

  const FloorRoomRect({
    required this.label,
    required this.sizeText,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.colorHex,
  });
}

class HousePlan {
  final String id;
  final String title;
  final String plotSize;
  final double plotMarlas;
  final String dimensions;
  final double coveredAreaSqFt;
  final int bedrooms;
  final int bathrooms;
  final int floors;
  final String style;
  final String highlights;
  final List<FloorRoomRect> rooms;

  const HousePlan({
    required this.id,
    required this.title,
    required this.plotSize,
    required this.plotMarlas,
    required this.dimensions,
    required this.coveredAreaSqFt,
    required this.bedrooms,
    required this.bathrooms,
    required this.floors,
    required this.style,
    required this.highlights,
    required this.rooms,
  });
}

class GuideStep {
  final String id;
  final int order;
  final String title;
  final String urduSubtitle;
  final String durationEstimate;
  final String proTip;
  final List<String> checklist;

  const GuideStep({
    required this.id,
    required this.order,
    required this.title,
    required this.urduSubtitle,
    required this.durationEstimate,
    required this.proTip,
    required this.checklist,
  });
}
