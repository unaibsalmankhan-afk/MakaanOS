import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../models/consultation_models.dart';

class PrivacySupportScreen extends StatelessWidget {
  const PrivacySupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const email = ConsultationCatalog.developerSupportEmail;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Privacy & Trust Matter',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Effective Date: December 2026\nDeveloper Contact: $email',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
                const SizedBox(height: 10),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.darkSlate,
                  ),
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Copy Support Email'),
                  onPressed: () {
                    Clipboard.setData(const ClipboardData(text: email));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Copied $email to clipboard!'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const _PolicySection(
            title: '1. Local-First Data Storage',
            body:
                'Your construction estimates, project budgets, Khata expenses, labor attendance (Hazri), construction schedules, and DWG/DXF/PDF takeoff measurements are stored locally on your device. We never sell or share your personal data with advertisers.',
          ),
          const _PolicySection(
            title: '2. DWG / DXF / PDF Drawings',
            body:
                'Any architectural drawing you import for Quantity Take-Off (QTO) is processed directly on your device unless you explicitly choose to share it during a 1-to-1 consultation with an expert engineer or architect.',
          ),
          const _PolicySection(
            title: '3. Subscriptions & 1-to-1 Online Consultations',
            body:
                'Optional subscription plans (Builder Pro / VIP Expert) and 1-to-1 consultation bookings are processed securely via Google Play Billing on Play Store builds. You may cancel or manage your subscription anytime in Google Play Store → Payments & subscriptions.',
          ),
          const _PolicySection(
            title: '4. Data Deletion & User Control',
            body:
                'You can clear all locally stored project data at any time from your Android device Settings → Apps → Clear Storage, or contact us at $email for any consultation booking deletion request.',
          ),
          const _PolicySection(
            title: '5. Contact & Support',
            body:
                'For technical help, consultation queries, or privacy questions, email us anytime at: $email',
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;

  const _PolicySection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: AppTheme.primaryAmber,
              ),
            ),
            const SizedBox(height: 6),
            Text(body, style: const TextStyle(fontSize: 13, height: 1.45)),
          ],
        ),
      ),
    );
  }
}
