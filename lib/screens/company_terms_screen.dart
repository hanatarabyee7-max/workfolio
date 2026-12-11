import 'package:flutter/material.dart';

import '../data/business_suite.dart';
import '../widgets/common.dart';

class CompanyTermsScreen extends StatefulWidget {
  const CompanyTermsScreen({super.key});
  @override
  State<CompanyTermsScreen> createState() => _CompanyTermsScreenState();
}

class _CompanyTermsScreenState extends State<CompanyTermsScreen> {
  bool accepted = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppText('Company Terms & Conditions')),
    body: Stack(
      children: [
        Positioned.fill(
          child: AmbientBackground(
            isDark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
        PageFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      'Business Suite Pro',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        fontFamily: displayFont,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const AppText(
                      'Company Terms & Conditions · EGP 25,000 / year',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 15),
                    for (final (index, term) in businessSuiteTerms.indexed) ...[
                      AppText(
                        '${index + 1}. ${term.$1}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AppText(term.$2, style: const TextStyle(height: 1.6)),
                      const SizedBox(height: 18),
                    ],
                    const Divider(),
                    CheckboxListTile(
                      key: const ValueKey('accept-company-terms'),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const AppText(
                        'I have read and agree to the Company Terms & Conditions.',
                      ),
                      value: accepted,
                      onChanged: (value) =>
                          setState(() => accepted = value ?? false),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('submit-company-terms'),
                        onPressed: accepted
                            ? () => Navigator.pop(context, true)
                            : null,
                        child: const AppText('Accept and submit for review'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
