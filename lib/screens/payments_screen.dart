import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';

import '../data/account_store.dart';
import '../data/payment_data.dart';
import '../data/business_suite.dart';
import '../widgets/common.dart';

Future<void> openPaymentCheckout(BuildContext context, PaymentQuote quote) =>
    showHistoryDialog<void>(
      historyName: 'payment-checkout',
      standalone: true,
      context: context,
      builder: (_) => PaymentCheckoutDialog(quote: quote),
    );

PaymentQuote companyQuote() => const PaymentQuote(
  purpose: PaymentPurpose.subscription,
  title: 'Business Suite Pro',
  recipient: 'Workfolio',
  amountMinor: annualSubscriptionMinor,
);
PaymentQuote sponsoredQuote() => PaymentQuote(
  purpose: PaymentPurpose.sponsored,
  title: 'Sponsored job advertisement',
  recipient: 'Workfolio',
  amountMinor: sponsoredPriceMinor,
);

class PaymentCheckoutDialog extends StatefulWidget {
  const PaymentCheckoutDialog({super.key, required this.quote});
  final PaymentQuote quote;
  @override
  State<PaymentCheckoutDialog> createState() => _PaymentCheckoutDialogState();
}

class _PaymentCheckoutDialogState extends State<PaymentCheckoutDialog> {
  String selectedMethod = 'Credit / debit card';

  static const methods = <(String, IconData, String)>[
    ('Credit / debit card', Icons.credit_card_rounded, 'Visa / Mastercard'),
    ('Apple Pay', Icons.apple, 'Pay with your Apple wallet'),
    ('Paymob', Icons.verified_user_outlined, 'Hosted payment gateway'),
    (
      'Bank transfer',
      Icons.account_balance_outlined,
      'Transfer from your bank',
    ),
    (
      'Mobile wallet',
      Icons.account_balance_wallet_outlined,
      'Vodafone Cash and other enabled wallets',
    ),
    ('Google Pay', Icons.payment_rounded, 'Pay with your Google wallet'),
  ];

  String get restriction {
    final account = AccountStore.instance;
    switch (widget.quote.purpose) {
      case PaymentPurpose.project:
        return 'Payment is available only after an official offer is accepted by the client.';
      case PaymentPurpose.subscription:
        if (account.companySubscriptionActive) {
          return 'Your Business Suite Pro subscription is already active.';
        }
        return account.accountType != 'Company' ||
                account.companyAccessStage ==
                    CompanyAccessStage.applicationRequired ||
                account.companyAccessStage == CompanyAccessStage.underReview
            ? 'Legal company verification must be approved before payment.'
            : 'Company approved. Awaiting a connected secure payment provider.';
      case PaymentPurpose.sponsored:
        if (widget.quote.amountMinor == null) {
          return 'Advertisement pricing must be configured before payment.';
        }
        return account.canPublishOpportunities
            ? 'A published job listing is required before purchasing promotion.'
            : 'A verified Hirer or active Business Suite Pro company account is required to promote a job.';
    }
  }

  @override
  void initState() {
    super.initState();
    AccountStore.instance.addListener(_onPaymentConfirmed);
  }

  void _onPaymentConfirmed() {
    if (widget.quote.purpose == PaymentPurpose.subscription &&
        AccountStore.instance.companySubscriptionActive &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    AccountStore.instance.removeListener(_onPaymentConfirmed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quote = widget.quote;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          child: ListenableBuilder(
            listenable: AccountStore.instance,
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: sky.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        Icons.lock_outline,
                        color: dark ? sky : navy,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            'Choose payment method',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              fontFamily: displayFont,
                            ),
                          ),
                          AppText(
                            'Secure checkout',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: appString(context, 'Close'),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: sky.withValues(alpha: .10),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: sky.withValues(alpha: .20),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AppText(
                                          quote.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        AppText(
                                          quote.purpose ==
                                                  PaymentPurpose.project
                                              ? 'Offer recipient: ${quote.recipient}'
                                              : quote.recipient,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: AppText(
                                      quote.amountMinor == null
                                          ? 'Not configured'
                                          : egp(quote.amountMinor!),
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800,
                                        color: dark ? sky : navy,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (quote.purpose ==
                                  PaymentPurpose.subscription) ...[
                                const SizedBox(height: 7),
                                _amountRow(
                                  'Approximate USD equivalent',
                                  'USD ${(annualSubscriptionMinor / 100 / configuredEgpPerUsd).toStringAsFixed(0)}',
                                ),
                                const AppText(
                                  'Annual subscription · 1 year',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                              if (quote.commissionMinor != null) ...[
                                const SizedBox(height: 7),
                                _amountRow(
                                  'Workfolio commission (6%)',
                                  egp(quote.commissionMinor!),
                                ),
                                _amountRow(
                                  'Freelancer net earnings (94%)',
                                  egp(quote.netMinor!),
                                ),
                              ],
                              const Divider(height: 15),
                              _amountRow(
                                'Processing fees',
                                'Awaiting provider quote',
                              ),
                              const AppText(
                                'Final amount is confirmed by the payment provider.',
                                style: TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        const AppText(
                          'Payment options',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 9),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 480 ? 2 : 1;
                            final tileWidth =
                                (constraints.maxWidth - (columns - 1) * 10) /
                                columns;
                            return Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                for (final method in methods)
                                  SizedBox(
                                    width: tileWidth,
                                    child: _methodTile(context, method),
                                  ),
                              ],
                            );
                          },
                        ),
                        if (quote.purpose == PaymentPurpose.project)
                          ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            childrenPadding: const EdgeInsets.only(bottom: 8),
                            title: const AppText('Protected project payment'),
                            children: [
                              for (final step in [
                                'Official offer accepted',
                                'Client confirms payment with provider',
                                'Funds held through licensed payment arrangement',
                                'Client approves deliverables',
                                'Freelancer net earnings released',
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.circle_outlined,
                                        size: 16,
                                        color: sky,
                                      ),
                                      const SizedBox(width: 7),
                                      Expanded(
                                        child: AppText(
                                          step,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const AppText(
                                'No funds held or released in this preview.',
                                style: TextStyle(color: orange, fontSize: 12),
                              ),
                            ],
                          ),
                        const SizedBox(height: 12),
                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline, size: 17, color: sky),
                            SizedBox(width: 7),
                            Expanded(
                              child: AppText(
                                'Payment methods depend on the connected provider and supported device. Payment credentials are entered only on the provider’s secure checkout.',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 22),
                AppText(
                  restriction,
                  style: const TextStyle(color: orange, fontSize: 12),
                ),
                const SizedBox(height: 4),
                const AppText(
                  'No payment provider is connected. No money will be charged.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.lock_outline, size: 18),
                  label: const AppText('Confirm payment'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _methodTile(BuildContext context, (String, IconData, String) method) {
    final selected = selectedMethod == method.$1;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        key: ValueKey('payment-method-${method.$1}'),
        onTap: () => setState(() => selectedMethod = method.$1),
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected
                ? sky.withValues(alpha: dark ? .14 : .10)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected
                  ? (dark ? sky : navy)
                  : Theme.of(context).dividerColor,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: sky.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(method.$2, size: 23, color: dark ? sky : navy),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      method.$1,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    AppText(method.$3, style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 19,
                color: selected
                    ? (dark ? sky : navy)
                    : Theme.of(context).colorScheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _amountRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: AppText(label, style: const TextStyle(fontSize: 12))),
        const SizedBox(width: 10),
        Flexible(
          child: AppText(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

class PaymentCenterScreen extends StatelessWidget {
  const PaymentCenterScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppText('Payments')),
    body: Stack(
      // Keep the backdrop viewport-sized, even when the content is short.
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: AmbientBackground(
            isDark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
        const PageFrame(child: PaymentCenter()),
      ],
    ),
  );
}

class PaymentCenter extends StatefulWidget {
  const PaymentCenter({super.key});
  @override
  State<PaymentCenter> createState() => _PaymentCenterState();
}

class _PaymentCenterState extends State<PaymentCenter> {
  @override
  void initState() {
    super.initState();
    PaymentDraftStore.instance.initialize();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      AccountStore.instance,
      PaymentDraftStore.instance,
    ]),
    builder: (context, _) {
      final account = AccountStore.instance;
      final isFreelancer = account.accountType == 'Freelancer';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Payment center',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          const AppText(
            'Manage payment previews, subscriptions and transaction history.',
          ),
          const SizedBox(height: 16),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  isFreelancer ? 'Earnings overview' : 'Spending overview',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 18,
                  runSpacing: 15,
                  children: [
                    for (final label
                        in isFreelancer
                            ? [
                                'Total earnings',
                                'Pending payments',
                                'Available balance',
                                'Platform fees',
                              ]
                            : [
                                'Total spending',
                                'Pending payments',
                                'Refunds',
                                'Completed payments',
                              ])
                      SizedBox(
                        width: 155,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(label),
                            const AppText(
                              '—',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const AppText(
                  'Balances and receipts require verified payment records. No live payment history is connected yet.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (account.accountType == 'Company') ...[
            _paymentCard(
              title: 'Business Suite Pro',
              detail:
                  'EGP 25,000 / year · Approx. USD ${(annualSubscriptionMinor / 100 / configuredEgpPerUsd).toStringAsFixed(0)}',
              status: account.companySubscriptionActive
                  ? 'Active until ${MaterialLocalizations.of(context).formatMediumDate(account.companySubscriptionExpiresAt!)}'
                  : account.isVerified
                  ? 'Awaiting payment provider'
                  : 'Legal approval required',
              icon: Icons.business_outlined,
              onTap: () => openPaymentCheckout(context, companyQuote()),
            ),
            const SizedBox(height: 12),
          ],
          if (!isFreelancer) ...[
            _paymentCard(
              title: 'Sponsored job advertisements',
              detail: sponsoredPriceMinor == null
                  ? 'Price not configured · charged separately'
                  : egp(sponsoredPriceMinor!),
              status: 'Published job and eligibility required',
              icon: Icons.campaign_outlined,
              onTap: () => openPaymentCheckout(context, sponsoredQuote()),
            ),
            const SizedBox(height: 12),
          ],
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText(
                  'Project payment previews',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const AppText(
                  'Saved offer drafts are not sent, accepted, or paid. Review the payment breakdown here.',
                ),
                if (PaymentDraftStore.instance.drafts.isEmpty) ...[
                  const SizedBox(height: 12),
                  const AppText(
                    'No offer drafts yet. Open a talent profile and select Hire, or create an official offer in Messages.',
                  ),
                ],
                for (final draft in PaymentDraftStore.instance.drafts) ...[
                  const Divider(height: 28),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: AppText(
                      draft.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: AppText(
                      '${draft.recipient} · ${egp(draft.agreedMinor)} · Draft',
                    ),
                    trailing: IconButton(
                      tooltip: 'Review checkout',
                      onPressed: () =>
                          openPaymentCheckout(context, draft.quote),
                      icon: const Icon(Icons.arrow_forward_ios_rounded),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => openPaymentCheckout(context, draft.quote),
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: const AppText('Review checkout'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          const CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'Transaction history',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                AppText(
                  'No confirmed transactions. Verified payments, invoices, refunds, and receipts will appear here when connected.',
                ),
              ],
            ),
          ),
        ],
      );
    },
  );

  Widget _paymentCard({
    required String title,
    required String detail,
    required String status,
    required IconData icon,
    required VoidCallback onTap,
  }) => CardBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: sky, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: AppText(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        AppText(detail),
        AppText(status, style: const TextStyle(color: orange)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onTap,
          icon: const Icon(Icons.receipt_long_outlined),
          label: const AppText('Review checkout'),
        ),
      ],
    ),
  );
}
