import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/app_models.dart';
import '../services/live_rates_service.dart';
import '../state/app_state.dart';

class DashboardScreen extends StatelessWidget {
  final AppState appState;
  final void Function(int tabIndex) onNavigateTab;
  final VoidCallback? onOpenConsult;
  final VoidCallback? onOpenPrivacy;

  const DashboardScreen({
    super.key,
    required this.appState,
    required this.onNavigateTab,
    this.onOpenConsult,
    this.onOpenPrivacy,
  });

  @override
  Widget build(BuildContext context) {
    final project = appState.activeProject;
    final rates = appState.rateCard;
    final isUrdu = appState.romanUrduLabels;
    final isContractor = appState.role == UserRole.contractor;

    final spentRatio = project.totalBudget > 0
        ? (project.totalSpent / project.totalBudget).clamp(0.0, 1.0)
        : 0.0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Vibrant Colorful Welcome Hero
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFEA580C),
                Color(0xFFD97706),
                Color(0xFF0284C7),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD97706).withValues(alpha: 0.28),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isContractor
                          ? 'Contractor / Supplier'
                          : 'Homeowner / Client',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.darkSlate,
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => appState.setRole(
                      isContractor ? UserRole.client : UserRole.contractor,
                    ),
                    icon: const Icon(Icons.swap_horiz, size: 16),
                    label: Text(
                      isUrdu ? 'Role Badlein' : 'Switch Role',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                isContractor
                    ? (isUrdu
                          ? 'Asaan Site Control, QTO aur Leads'
                          : 'Easy Site Control, QTO & Leads')
                    : (isUrdu
                          ? 'Ghar Banana Ab Bilkul Asaan!'
                          : 'Build Your Home the Easy Way!'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isUrdu
                    ? 'DWG/PDF se Quantity Take-Off nikalein, kharcha ginen, khata aur hazri rakhein — bas aik tap mein.'
                    : 'Upload DWG/PDF for QTO, estimate cost, track khata & hire verified pros in one tap.',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Colorful Easy-Tap Action Cards
        Text(
          isUrdu ? 'Kya Karna Chahte Hain? (1 Tap)' : 'What Would You Like to Do?',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),

        // Featured DWG/PDF QTO Banner Button
        InkWell(
          onTap: () => onNavigateTab(4),
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0284C7), Color(0xFF4F46E5)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.architecture_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isUrdu
                            ? 'DWG / PDF Drawing → Quantity Take-Off'
                            : 'DWG / PDF Drawing → Quantity Take-Off',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isUrdu
                            ? 'Naksha load karein aur eent, cement, sariya ka pakka hisab nikalen'
                            : 'Import CAD/PDF drawings & calculate exact BOQ quantities',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 1-to-1 Expert Consultation & Subscription Banner
        if (onOpenConsult != null) ...[
          InkWell(
            onTap: onOpenConsult,
            borderRadius: BorderRadius.circular(18),
            child: Ink(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.video_call_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isUrdu
                              ? '1-to-1 Expert Engineer & Architect Call'
                              : '1-to-1 Expert Engineer & Architect Consult',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isUrdu
                              ? 'Pro Subscription lein aur mahir engineers se seedha video mashwara karein'
                              : 'Subscribe & book live 1-on-1 video consultations & drawing reviews',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.65,
          children: [
            _ColorfulTile(
              icon: Icons.calculate_rounded,
              startColor: const Color(0xFFF59E0B),
              endColor: const Color(0xFFEA580C),
              title: isUrdu ? 'Cost Calculator' : 'BOQ Calculator',
              subtitle: isUrdu ? '3 Marla - 1 Kanal' : 'Grey & Finishing',
              onTap: () => onNavigateTab(1),
            ),
            _ColorfulTile(
              icon: Icons.account_balance_wallet_rounded,
              startColor: const Color(0xFF10B981),
              endColor: const Color(0xFF047857),
              title: isUrdu ? 'Site Khata & Hazri' : 'Site & Khata',
              subtitle: '${project.workers.length} workers • Bills',
              onTap: () => onNavigateTab(2),
            ),
            _ColorfulTile(
              icon: Icons.storefront_rounded,
              startColor: const Color(0xFFEC4899),
              endColor: const Color(0xFFBE185D),
              title: isUrdu ? 'Thekedar & Material' : 'Marketplace',
              subtitle: '${appState.listings.length} verified pros',
              onTap: () => onNavigateTab(3),
            ),
            _ColorfulTile(
              icon: Icons.map_rounded,
              startColor: const Color(0xFF8B5CF6),
              endColor: const Color(0xFF6D28D9),
              title: isUrdu ? '2D Maps & Guide' : 'Plans & Guide',
              subtitle: isUrdu ? 'Nakshay + Checklist' : '2D Plans + Tips',
              onTap: () => onNavigateTab(4),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Active Project Summary Card
        Row(
          children: [
            Text(
              isUrdu ? 'Active Site Progress' : 'Active Project',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => onNavigateTab(2),
              child: Text(isUrdu ? 'Khata Kholen →' : 'Open Site →'),
            ),
          ],
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${project.location} • ${project.plotSizeLabel}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Chip(
                      label: Text(
                        '${project.progressPercent.round()}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      backgroundColor: AppTheme.emerald,
                      side: BorderSide.none,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Stage: ${project.currentStage}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: spentRatio,
                    minHeight: 9,
                    backgroundColor: const Color(0xFFE2E8F0),
                    color: spentRatio > 0.9
                        ? Colors.redAccent
                        : AppTheme.primaryAmber,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _MiniMetric(
                      label: isUrdu ? 'Total Budget' : 'Budget',
                      value: PkrFormatter.compact(project.totalBudget),
                      color: const Color(0xFF2563EB),
                    ),
                    _MiniMetric(
                      label: isUrdu ? 'Kharch Hua' : 'Spent',
                      value: PkrFormatter.compact(project.totalSpent),
                      color: AppTheme.emerald,
                    ),
                    _MiniMetric(
                      label: isUrdu ? 'Baqaya' : 'Pending',
                      value: PkrFormatter.compact(project.pendingDues),
                      color: Colors.deepOrange,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Today's Live Monthly PKR Market Rates
        Row(
          children: [
            Expanded(
              child: Text(
                isUrdu
                    ? 'Live Rates • ${appState.ratesMonthLabel}'
                    : 'Live Market Rates • ${appState.ratesMonthLabel}',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                appState.refreshLiveMonthlyRates();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${appState.selectedCity} (${appState.ratesMonthLabel}) ke live rates refresh ho gaye!',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(isUrdu ? 'Live Sync' : 'Refresh'),
            ),
          ],
        ),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: LiveRatesService.supportedCities.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (_, idx) {
              final city = LiveRatesService.supportedCities[idx];
              final selected = city == appState.selectedCity;
              return ChoiceChip(
                label: Text(city, style: const TextStyle(fontSize: 12)),
                selected: selected,
                selectedColor: AppTheme.primaryAmber.withValues(alpha: 0.22),
                onSelected: (_) => appState.setCityAndRefreshLiveRates(city),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.emerald,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        appState.ratesCustomEdited
                            ? 'Custom Dealer Rates (${appState.selectedCity} • ${appState.ratesMonthLabel})'
                            : 'Live Monthly Auto-Rates • ${appState.selectedCity} • ${appState.ratesMonthLabel}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),
                _RateRow(
                  label: 'Cement (50kg Bag)',
                  rate: 'Rs. ${rates.cementPerBag.round()} / bag',
                  dotColor: const Color(0xFFF59E0B),
                ),
                const Divider(height: 16),
                _RateRow(
                  label: 'Deformed Steel (60 Grade)',
                  rate: 'Rs. ${rates.steelPerKg.round()} / kg',
                  dotColor: const Color(0xFF2563EB),
                ),
                const Divider(height: 16),
                _RateRow(
                  label: 'Awwal Bricks (Eent)',
                  rate: 'Rs. ${rates.brickPerUnit.toStringAsFixed(1)} / unit',
                  dotColor: const Color(0xFFEA580C),
                ),
                const Divider(height: 16),
                _RateRow(
                  label: 'Margalla Crush (Bajri)',
                  rate: 'Rs. ${rates.crushPerCft.round()} / cft',
                  dotColor: const Color(0xFF10B981),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorfulTile extends StatelessWidget {
  final IconData icon;
  final Color startColor;
  final Color endColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ColorfulTile({
    required this.icon,
    required this.startColor,
    required this.endColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: startColor.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _RateRow extends StatelessWidget {
  final String label;
  final String rate;
  final Color dotColor;

  const _RateRow({
    required this.label,
    required this.rate,
    required this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        Text(
          rate,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: AppTheme.darkSlate,
          ),
        ),
      ],
    );
  }
}
