import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/account_store.dart';
import '../data/business_suite.dart';
import '../widgets/common.dart';
import 'complete_profile_screen.dart';
import 'payments_screen.dart';

class CompanyAccessScreen extends StatefulWidget {
  const CompanyAccessScreen({
    super.key,
    required this.onLogout,
    this.autoOpenCheckout = true,
  });
  final VoidCallback onLogout;
  final bool autoOpenCheckout;
  @override
  State<CompanyAccessScreen> createState() => _CompanyAccessScreenState();
}

class _CompanyAccessScreenState extends State<CompanyAccessScreen> {
  bool _checkoutOpened = false;
  bool _checking = false;
  Future<void> _completeApplication() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    await pushHistoryRoute<bool>(
      context,
      name: 'company-application',
      createRoute: (_) => MaterialPageRoute<bool>(
        builder: (_) => CompleteProfileScreen(
          fullName:
              prefs.getString('company_representative') ??
              prefs.getString('profile_name') ??
              '',
          email: prefs.getString('profile_email') ?? '',
          initialType: 'Company',
        ),
      ),
    );
  }

  Future<void> _refresh() async {
    setState(() => _checking = true);
    await AccountStore.instance.initialize();
    if (mounted) setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    final account = AccountStore.instance;
    return ListenableBuilder(
      listenable: account,
      builder: (context, _) {
        final stage = account.companyAccessStage;
        final approved = stage == CompanyAccessStage.paymentRequired;
        final incomplete = stage == CompanyAccessStage.applicationRequired;
        if (approved && widget.autoOpenCheckout && !_checkoutOpened) {
          _checkoutOpened = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                account.companyAccessStage ==
                    CompanyAccessStage.paymentRequired) {
              openPaymentCheckout(context, companyQuote());
            }
          });
        }
        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: AmbientBackground(
                  isDark: Theme.of(context).brightness == Brightness.dark,
                ),
              ),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: GlassSurface(
                        radius: 26,
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Center(child: BrandMark(size: 48)),
                            const SizedBox(height: 16),
                            Icon(
                              incomplete
                                  ? Icons.assignment_outlined
                                  : approved
                                  ? Icons.verified_rounded
                                  : Icons.hourglass_top_rounded,
                              size: 58,
                              color: sky,
                            ),
                            const SizedBox(height: 14),
                            AppText(
                              incomplete
                                  ? 'Complete your company application'
                                  : approved
                                  ? 'Review is done'
                                  : 'Account under review',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                                fontFamily: displayFont,
                              ),
                            ),
                            const SizedBox(height: 10),
                            AppText(
                              incomplete
                                  ? 'Complete company details, legal documents and the Company Terms & Conditions.'
                                  : approved
                                  ? 'Your company application has been approved. Activate Business Suite Pro to access your account.'
                                  : 'Your company application is awaiting approval. Account access and payment remain locked until the review is complete.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(height: 1.5),
                            ),
                            const SizedBox(height: 20),
                            const Divider(),
                            _step('Company application and terms', !incomplete),
                            _step('Company verification review', approved),
                            _step('Business Suite Pro payment', false),
                            const Divider(),
                            const SizedBox(height: 14),
                            if (approved) ...[
                              const AppText(
                                'Business Suite Pro',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const AppText(
                                'EGP 25,000 / year',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 10),
                              FilledButton.icon(
                                onPressed: () => openPaymentCheckout(
                                  context,
                                  companyQuote(),
                                ),
                                icon: const Icon(Icons.payments_outlined),
                                label: const AppText('Pay annual subscription'),
                              ),
                              const SizedBox(height: 8),
                              const AppText(
                                'Your account opens only after payment confirmation. No payment provider is connected in this preview.',
                                style: TextStyle(color: orange),
                              ),
                            ] else if (incomplete)
                              FilledButton(
                                onPressed: _completeApplication,
                                child: const AppText(
                                  'Complete company application',
                                ),
                              )
                            else ...[
                              const AppText(
                                'Review status: Pending Review',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 10),
                              const AppText(
                                'This frontend has no connected review service; a real approval must come from the backend.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12, color: orange),
                              ),
                            ],
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _checking ? null : _refresh,
                              icon: const Icon(Icons.refresh),
                              label: AppText(
                                _checking
                                    ? 'Checking…'
                                    : 'Check review / payment status',
                              ),
                            ),
                            TextButton(
                              onPressed: widget.onLogout,
                              child: const AppText('Sign out'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _step(String label, bool complete) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Icon(
          complete ? Icons.check_circle : Icons.radio_button_unchecked,
          color: sky,
        ),
        const SizedBox(width: 10),
        Expanded(child: AppText(label)),
      ],
    ),
  );
}
