enum SubscriptionTier { free, builderPro, vipAnnual }

class SubscriptionPlan {
  final SubscriptionTier tier;
  final String playStoreProductId;
  final String name;
  final String priceLabel;
  final String billingCycle;
  final String badge;
  final int includedSessionsPerMonth;
  final int accentHex;
  final List<String> features;

  const SubscriptionPlan({
    required this.tier,
    required this.playStoreProductId,
    required this.name,
    required this.priceLabel,
    required this.billingCycle,
    required this.badge,
    required this.includedSessionsPerMonth,
    required this.accentHex,
    required this.features,
  });
}

class ExpertConsultant {
  final String id;
  final String name;
  final String title;
  final String credential;
  final String city;
  final int experienceYears;
  final double rating;
  final int sessionsCompleted;
  final int singleSessionFeePkr;
  final List<String> specialties;
  final List<String> availableSlots;

  const ExpertConsultant({
    required this.id,
    required this.name,
    required this.title,
    required this.credential,
    required this.city,
    required this.experienceYears,
    required this.rating,
    required this.sessionsCompleted,
    required this.singleSessionFeePkr,
    required this.specialties,
    required this.availableSlots,
  });
}

class ConsultationBooking {
  final String id;
  final String expertName;
  final String expertTitle;
  final String dateLabel;
  final String timeSlot;
  final String mode; // Video Call, Audio Call, Drawing Review
  final String topic;
  final bool coveredBySubscription;
  final int feePkr;
  final String status; // Confirmed, Completed

  const ConsultationBooking({
    required this.id,
    required this.expertName,
    required this.expertTitle,
    required this.dateLabel,
    required this.timeSlot,
    required this.mode,
    required this.topic,
    required this.coveredBySubscription,
    required this.feePkr,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'expertName': expertName,
    'expertTitle': expertTitle,
    'dateLabel': dateLabel,
    'timeSlot': timeSlot,
    'mode': mode,
    'topic': topic,
    'coveredBySubscription': coveredBySubscription,
    'feePkr': feePkr,
    'status': status,
  };

  factory ConsultationBooking.fromJson(Map<String, dynamic> json) {
    return ConsultationBooking(
      id: json['id'] as String,
      expertName: json['expertName'] as String,
      expertTitle: json['expertTitle'] as String,
      dateLabel: json['dateLabel'] as String,
      timeSlot: json['timeSlot'] as String,
      mode: json['mode'] as String? ?? 'Video Call',
      topic: json['topic'] as String? ?? '',
      coveredBySubscription: json['coveredBySubscription'] as bool? ?? false,
      feePkr: (json['feePkr'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'Confirmed',
    );
  }
}

class ConsultationCatalog {
  static const String developerSupportEmail = 'unaibsalmankhan@gmail.com';

  static const List<SubscriptionPlan> plans = [
    SubscriptionPlan(
      tier: SubscriptionTier.free,
      playStoreProductId: 'free_starter',
      name: 'Starter Free',
      priceLabel: 'Rs. 0',
      billingCycle: 'Forever Free',
      badge: 'Basic',
      includedSessionsPerMonth: 0,
      accentHex: 0xFF64748B,
      features: [
        'Cost & BOQ Calculator (Live Monthly Rates)',
        'Site Khata, Labor Hazri & Easy Schedule',
        '2D House Maps & Quality Checklist',
        'Pay-per-session 1-to-1 Expert Consultation',
      ],
    ),
    SubscriptionPlan(
      tier: SubscriptionTier.builderPro,
      playStoreProductId: 'tameerpro_builder_pro_monthly',
      name: 'Builder Pro',
      priceLabel: 'Rs. 1,499',
      billingCycle: '/ month',
      badge: 'Most Popular',
      includedSessionsPerMonth: 2,
      accentHex: 0xFFEA580C,
      features: [
        '2× Free 1-to-1 Video Consultations / month',
        'Direct Architect & PEC Civil Engineer Guidance',
        'Unlimited DWG/DXF/PDF Drawing QTO & CSV Export',
        'Drawing Cost Audit & Foundation Advice',
      ],
    ),
    SubscriptionPlan(
      tier: SubscriptionTier.vipAnnual,
      playStoreProductId: 'tameerpro_vip_expert_monthly',
      name: 'VIP Architect & Contractor',
      priceLabel: 'Rs. 3,999',
      billingCycle: '/ month',
      badge: 'Unlimited 1-to-1',
      includedSessionsPerMonth: 10,
      accentHex: 0xFF4F46E5,
      features: [
        'Up to 10× 1-to-1 Expert Engineer/Architect Calls / mo',
        'Structural Steel & RCC Drawing Verification',
        'Priority Contractor & Material Supplier Leads',
        'Dedicated Support ($developerSupportEmail)',
      ],
    ),
  ];

  static const List<ExpertConsultant> experts = [
    ExpertConsultant(
      id: 'exp-eng-1',
      name: 'Engr. Unaib Salman Khan',
      title: 'Principal Civil & Structural Engineer',
      credential: 'PEC Registered • M.Sc Structural Eng.',
      city: 'Islamabad / Online Worldwide',
      experienceYears: 12,
      rating: 4.9,
      sessionsCompleted: 215,
      singleSessionFeePkr: 2500,
      specialties: ['Grey Structure Audit', 'RCC Steel Design', 'BOQ & QTO Verification'],
      availableSlots: ['11:00 AM', '02:00 PM', '05:30 PM', '08:00 PM'],
    ),
    ExpertConsultant(
      id: 'exp-arch-2',
      name: 'Ar. Ayesha Siddiqui',
      title: 'Senior Residential Architect',
      credential: 'PCATP Registered • 5 Marla - 2 Kanal',
      city: 'Lahore / Online',
      experienceYears: 10,
      rating: 4.9,
      sessionsCompleted: 178,
      singleSessionFeePkr: 2200,
      specialties: ['2D/3D Floor Plans', 'Modern Elevation', 'LDA/DHA/Bahria By-Laws'],
      availableSlots: ['10:30 AM', '01:00 PM', '04:00 PM', '07:00 PM'],
    ),
    ExpertConsultant(
      id: 'exp-qs-3',
      name: 'Engr. Hamza Tariq',
      title: 'Lead Quantity Surveyor (QTO & Cost)',
      credential: 'B.Sc Civil • DWG/PDF BOQ Specialist',
      city: 'Karachi / Online',
      experienceYears: 9,
      rating: 4.8,
      sessionsCompleted: 142,
      singleSessionFeePkr: 1800,
      specialties: ['DWG/PDF Quantity Take-Off', 'Contractor Rate Negotiation', 'Finishing Budget'],
      availableSlots: ['12:00 PM', '03:00 PM', '06:00 PM', '09:00 PM'],
    ),
  ];
}
