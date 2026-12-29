import 'package:material_ui/material_ui.dart';
import '../models/app_models.dart';
import '../state/app_state.dart';
import 'calculator_screen.dart';
import 'consult_subscribe_screen.dart';
import 'dashboard_screen.dart';
import 'marketplace_screen.dart';
import 'plans_guides_screen.dart';
import 'privacy_support_screen.dart';
import 'site_management_screen.dart';

class HomeShell extends StatefulWidget {
  final AppState appState;

  const HomeShell({super.key, required this.appState});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  void _openConsultScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListenableBuilder(
          listenable: widget.appState,
          builder: (_, _) => ConsultSubscribeScreen(appState: widget.appState),
        ),
      ),
    );
  }

  void _openPrivacyScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PrivacySupportScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final isContractor = widget.appState.role == UserRole.contractor;
        final isUrdu = widget.appState.romanUrduLabels;

        final titles = [
          'TameerPro',
          isUrdu ? 'Cost & BOQ Calculator' : 'BOQ Cost Calculator',
          isUrdu ? 'Site Khata & Hazri' : 'Site Management',
          isUrdu ? 'Services & Materials' : 'Marketplace',
          isUrdu ? 'DWG/PDF QTO & Plans' : 'Drawing QTO & Plans',
        ];

        final screens = [
          DashboardScreen(
            appState: widget.appState,
            onNavigateTab: (idx) => setState(() => _tabIndex = idx),
            onOpenConsult: _openConsultScreen,
            onOpenPrivacy: _openPrivacyScreen,
          ),
          CalculatorScreen(
            appState: widget.appState,
            onProjectCreated: () => setState(() => _tabIndex = 2),
          ),
          SiteManagementScreen(appState: widget.appState),
          MarketplaceScreen(appState: widget.appState),
          PlansGuidesScreen(
            appState: widget.appState,
            onOpenCalculator: () => setState(() => _tabIndex = 1),
            onProjectCreated: () => setState(() => _tabIndex = 2),
          ),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.construction_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    titles[_tabIndex],
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: '1-to-1 Expert Consultation & Pro',
                icon: const Icon(
                  Icons.workspace_premium_rounded,
                  color: Color(0xFFFCD34D),
                ),
                onPressed: _openConsultScreen,
              ),
              IconButton(
                tooltip: 'Privacy Policy & Support',
                icon: const Icon(Icons.privacy_tip_outlined),
                onPressed: _openPrivacyScreen,
              ),
              IconButton(
                tooltip: isContractor
                    ? 'Switch to Homeowner Mode'
                    : 'Switch to Contractor Mode',
                icon: Icon(
                  isContractor
                      ? Icons.engineering_rounded
                      : Icons.home_work_rounded,
                ),
                onPressed: () {
                  widget.appState.setRole(
                    isContractor ? UserRole.client : UserRole.contractor,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 2),
                      content: Text(
                        isContractor
                            ? 'Switched to Homeowner / Client Mode'
                            : 'Switched to Contractor / Supplier Mode',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: IndexedStack(index: _tabIndex, children: screens),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.calculate_outlined),
                selectedIcon: Icon(Icons.calculate_rounded),
                label: 'Calculator',
              ),
              NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: Icon(Icons.account_balance_wallet_rounded),
                label: 'Site Khata',
              ),
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront_rounded),
                label: 'Market',
              ),
              NavigationDestination(
                icon: Icon(Icons.architecture_outlined),
                selectedIcon: Icon(Icons.architecture_rounded),
                label: 'QTO & Plans',
              ),
            ],
          ),
        );
      },
    );
  }
}
