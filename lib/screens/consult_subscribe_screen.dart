import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/consultation_models.dart';
import '../state/app_state.dart';

class ConsultSubscribeScreen extends StatefulWidget {
  final AppState appState;

  const ConsultSubscribeScreen({super.key, required this.appState});

  @override
  State<ConsultSubscribeScreen> createState() => _ConsultSubscribeScreenState();
}

class _ConsultSubscribeScreenState extends State<ConsultSubscribeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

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

  void _openBookingSheet(ExpertConsultant expert) {
    final topicCtrl = TextEditingController(
      text: '5 Marla house drawing & grey structure review',
    );
    String selectedSlot = expert.availableSlots.first;
    String selectedMode = 'Video Call (1-to-1)';
    final now = DateTime.now().add(const Duration(days: 1));
    String selectedDate = PkrFormatter.dateShort(now);
    final hasFreeCredit = widget.appState.remainingConsultCredits > 0;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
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
                Text(
                  'Book 1-to-1 Session: ${expert.name}',
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${expert.title} • ${expert.credential}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: hasFreeCredit
                        ? AppTheme.emerald.withValues(alpha: 0.12)
                        : AppTheme.primaryAmber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        hasFreeCredit ? Icons.verified : Icons.workspace_premium,
                        color: hasFreeCredit
                            ? AppTheme.emerald
                            : AppTheme.primaryAmber,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          hasFreeCredit
                              ? 'Included FREE with your active subscription (${widget.appState.remainingConsultCredits} credits left)!'
                              : 'Single Session Fee: Rs. ${PkrFormatter.withCommas(expert.singleSessionFeePkr)} (or Subscribe to Builder Pro for 2 FREE calls/mo!)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Time Slot Chunein:',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: expert.availableSlots
                      .map(
                        (slot) => ChoiceChip(
                          label: Text(slot),
                          selected: selectedSlot == slot,
                          selectedColor: AppTheme.primaryAmber.withValues(
                            alpha: 0.22,
                          ),
                          onSelected: (_) =>
                              setSheetState(() => selectedSlot = slot),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedMode,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Consultation Mode',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Video Call (1-to-1)',
                      child: Text('Video Call (1-to-1)'),
                    ),
                    DropdownMenuItem(
                      value: 'Audio Call',
                      child: Text('Audio Call'),
                    ),
                    DropdownMenuItem(
                      value: 'DWG / PDF Drawing Review',
                      child: Text('DWG / PDF Drawing Review'),
                    ),
                  ],
                  onChanged: (v) => setSheetState(
                    () => selectedMode = v ?? 'Video Call (1-to-1)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: topicCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Apna Sawal / Plot Detail Likhein',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.video_call_rounded),
                    label: Text(
                      hasFreeCredit
                          ? 'Confirm Free Pro Booking ($selectedDate)'
                          : 'Confirm Booking — Rs. ${PkrFormatter.withCommas(expert.singleSessionFeePkr)}',
                    ),
                    onPressed: () {
                      widget.appState.bookExpertConsultation(
                        expert: expert,
                        dateLabel: selectedDate,
                        timeSlot: selectedSlot,
                        mode: selectedMode,
                        topic: topicCtrl.text.trim().isEmpty
                            ? 'General construction advice'
                            : topicCtrl.text.trim(),
                      );
                      Navigator.pop(ctx);
                      _tabController.animateTo(2);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '1-to-1 Consultation booked with ${expert.name} ($selectedSlot)!',
                          ),
                        ),
                      );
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

  @override
  Widget build(BuildContext context) {
    final activePlan = ConsultationCatalog.plans.firstWhere(
      (p) => p.tier == widget.appState.activeSubscription,
      orElse: () => ConsultationCatalog.plans.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expert 1-to-1 & Subscriptions'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFFFCD34D),
          unselectedLabelColor: Colors.white70,
          indicatorColor: const Color(0xFFFCD34D),
          tabs: [
            const Tab(text: '1-to-1 Experts'),
            const Tab(text: 'Subscriptions'),
            Tab(text: 'My Calls (${widget.appState.bookings.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildExpertsTab(activePlan),
          _buildSubscriptionsTab(activePlan),
          _buildBookingsTab(),
        ],
      ),
    );
  }

  Widget _buildExpertsTab(SubscriptionPlan activePlan) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4F46E5), Color(0xFF0284C7)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '1-to-1 Online Consultation',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Verified PEC Civil Engineers aur Architects se seedha video call par mashwara, naksha review aur cost check karwayein.',
                style: TextStyle(color: Colors.white70, fontSize: 12.5),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Chip(
                    label: Text(
                      'Plan: ${activePlan.name} (${widget.appState.remainingConsultCredits} free calls left)',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...ConsultationCatalog.experts.map(
          (expert) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: const Color(0xFF4F46E5),
                        child: Text(
                          expert.name.split(' ').last[0],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              expert.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              expert.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12.5,
                                color: Color(0xFF4F46E5),
                              ),
                            ),
                            Text(
                              '${expert.credential} • ${expert.experienceYears} yrs exp',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '★ ${expert.rating}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                            color: AppTheme.primaryAmber,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: expert.specialties
                        .map(
                          (s) => Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(s, style: const TextStyle(fontSize: 11)),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.appState.remainingConsultCredits > 0
                              ? 'FREE with Subscription'
                              : 'Rs. ${PkrFormatter.withCommas(expert.singleSessionFeePkr)} / session',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.emerald,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _openBookingSheet(expert),
                        icon: const Icon(Icons.video_call_rounded, size: 18),
                        label: const Text('Book 1-to-1'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubscriptionsTab(SubscriptionPlan activePlan) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Subscription Plans (Google Play Billing Ready)',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(
          'Subscribe karein aur har mahine Expert Civil Engineers & Architects se 1-to-1 online guidance payein.',
          style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 14),
        ...ConsultationCatalog.plans.map((plan) {
          final isCurrent = plan.tier == activePlan.tier;
          final accent = Color(plan.accentHex);
          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: isCurrent ? accent : const Color(0xFFE2E8F0),
                width: isCurrent ? 2.2 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          plan.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isCurrent ? 'ACTIVE PLAN' : plan.badge,
                          style: TextStyle(
                            color: accent,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        plan.priceLabel,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        plan.billingCycle,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...plan.features.map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, size: 16, color: accent),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(f, style: const TextStyle(fontSize: 13)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isCurrent ? Colors.grey.shade300 : accent,
                        foregroundColor: isCurrent ? Colors.black87 : Colors.white,
                      ),
                      onPressed: isCurrent
                          ? null
                          : () {
                              widget.appState.activateSubscription(plan.tier);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${plan.name} activated! (${plan.includedSessionsPerMonth} expert consultation credits unlocked)',
                                  ),
                                ),
                              );
                            },
                      child: Text(
                        isCurrent ? 'Current Plan' : 'Subscribe to ${plan.name}',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBookingsTab() {
    final bookings = widget.appState.bookings;
    if (bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.video_call_outlined,
                size: 48,
                color: Colors.grey,
              ),
              const SizedBox(height: 8),
              const Text(
                'Abhi koi 1-to-1 consultation book nahi hui.\n"1-to-1 Experts" tab se kisi bhi Engineer ya Architect ke sath call book karein.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _tabController.animateTo(0),
                child: const Text('Browse Experts'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (_, idx) {
        final b = bookings[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFEDE9FE),
              child: Icon(Icons.video_call_rounded, color: Color(0xFF4F46E5)),
            ),
            title: Text(
              b.expertName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${b.dateLabel} • ${b.timeSlot} • ${b.mode}\nTopic: ${b.topic}\n${b.coveredBySubscription ? "Covered by Subscription" : "Fee: Rs. ${PkrFormatter.withCommas(b.feePkr)}"}',
            ),
            isThreeLine: true,
            trailing: Chip(
              label: Text(b.status, style: const TextStyle(fontSize: 11)),
              backgroundColor: AppTheme.emerald.withValues(alpha: 0.14),
              side: BorderSide.none,
            ),
          ),
        );
      },
    );
  }
}
