import '../widgets/form_design.dart';
import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';

import '../data/payment_data.dart';
import 'payments_screen.dart';
import '../widgets/common.dart';

class ProjectWorkspacePage extends StatefulWidget {
  const ProjectWorkspacePage({super.key, this.initialView, this.onViewChanged});
  final String? initialView;
  final ValueChanged<String?>? onViewChanged;
  @override
  State<ProjectWorkspacePage> createState() => _ProjectWorkspacePageState();
}

class _ProjectWorkspacePageState extends State<ProjectWorkspacePage> {
  static const _views = <String, String>{
    'active-projects': 'Active projects',
    'official-offers': 'Official offers',
    'applications': 'Applications',
    'payments': 'Payments',
    'disputes': 'Disputes',
  };
  late String section = _views[widget.initialView] ?? 'Active projects';

  @override
  void didUpdateWidget(covariant ProjectWorkspacePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialView != oldWidget.initialView) {
      section = _views[widget.initialView] ?? 'Active projects';
    }
  }

  void _selectView(String key) {
    setState(() => section = _views[key]!);
    widget.onViewChanged?.call(key == 'active-projects' ? null : key);
  }
  @override
  void initState() {
    super.initState();
    PaymentDraftStore.instance.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Project workspace',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const AppText(
            'Manage official offers, project progress and payments in one place.',
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final view in _views.entries)
                ChoiceChip(
                  label: AppText(view.value),
                  selected: section == view.value,
                  onSelected: (_) => _selectView(view.key),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (section == 'Payments')
            const PaymentCenter()
          else if (section == 'Official offers')
            ListenableBuilder(
              listenable: PaymentDraftStore.instance,
              builder: (context, _) {
                final drafts = PaymentDraftStore.instance.drafts;
                return CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppText(
                        'Official offer drafts',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (drafts.isEmpty)
                        const AppText(
                          'Create a draft from the Hire button in a talent profile or in Messages.',
                        ),
                      if (drafts.isNotEmpty)
                        const AppText(
                          'These drafts are saved locally. Sending and acceptance require a backend.',
                        ),
                      for (final draft in drafts) ...[
                        const Divider(height: 26),
                        AppText(
                          draft.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        AppText(draft.recipient),
                        AppText(egp(draft.agreedMinor)),
                        AppText(
                          'Deadline: ${MaterialLocalizations.of(context).formatMediumDate(draft.deadline)}',
                        ),
                        const Chip(label: AppText('Draft · not sent')),
                        OutlinedButton.icon(
                          onPressed: () =>
                              openPaymentCheckout(context, draft.quote),
                          icon: const Icon(Icons.receipt_long_outlined),
                          label: const AppText('Review checkout'),
                        ),
                      ],
                    ],
                  ),
                );
              },
            )
          else
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    section == 'Disputes'
                        ? Icons.gavel_outlined
                        : section == 'Official offers'
                        ? Icons.description_outlined
                        : Icons.work_outline,
                    size: 32,
                    color: sky,
                  ),
                  const SizedBox(height: 10),
                  AppText(
                    'No ${section.toLowerCase()} to display',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppText(
                    section == 'Active projects'
                        ? 'Accepted and paid projects will appear here with deadlines, deliverables, revisions and payment status.'
                        : section == 'Disputes'
                        ? 'Complaints and evidence are linked to official projects and require administrative review.'
                        : section == 'Applications'
                        ? 'Applications and hiring decisions will appear here.'
                        : 'Official offers can be drafted in Messages; sending and acceptance require a connected backend.',
                  ),
                  const SizedBox(height: 10),
                  const AppText(
                    'Live records require the backend connection.',
                    style: TextStyle(color: orange),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showOfferDraft(BuildContext context, String recipient) async {
  final form = GlobalKey<FormState>();
  final fields = {
    for (final label in [
      'Project title',
      'Description',
      'Agreed price (EGP)',
      'Deliverables',
      'Terms and conditions',
    ])
      label: TextEditingController(),
  };
  DateTime? deadline;
  final draft = await showHistoryDialog<OfferDraft>(
    context: context,
    historyName: 'official-offer-draft',
    replayPayload: recipient,
    builder: (context) => StatefulBuilder(
      builder: (context, refresh) {
        final amount = parseEgpMinor(fields['Agreed price (EGP)']!.text);
        return AlertDialog(
          backgroundColor: WorkfolioFormDesign.panel(context),
          surfaceTintColor: Colors.transparent,
          title: AppText('Official offer draft · $recipient'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final field in fields.entries) ...[
                      TextFormField(
                        style: WorkfolioFormDesign.value(context),
                        controller: field.value,
                        maxLines:
                            field.key == 'Description' ||
                                field.key == 'Deliverables' ||
                                field.key == 'Terms and conditions'
                            ? 3
                            : 1,
                        keyboardType: field.key.contains('price')
                            ? const TextInputType.numberWithOptions(
                                decimal: true,
                              )
                            : null,
                        decoration: WorkfolioFormDesign.decoration(
                          context,
                          InputDecoration(
                            labelText: field.key,
                          ),
                        ),
                        onChanged: (_) => refresh(() {}),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Required'
                            : field.key.contains('price') &&
                                  parseEgpMinor(value) == null
                            ? 'Enter a positive amount'
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    OutlinedButton.icon(
                      onPressed: () async {
                        final date = await showHistoryDatePicker(
                          context: context,
                          initialDate: deadline ?? DateTime.now(),
                          firstDate: DateTime.now().subtract(
                            const Duration(days: 1),
                          ),
                          lastDate: DateTime.now().add(
                            const Duration(days: 730),
                          ),
                        );
                        if (date != null && context.mounted) {
                          refresh(() => deadline = date);
                        }
                      },
                      icon: const Icon(Icons.calendar_month),
                      label: AppText(
                        deadline == null
                            ? 'Select deadline'
                            : MaterialLocalizations.of(
                                context,
                              ).formatMediumDate(deadline!),
                      ),
                    ),
                    if (amount != null && amount > 0) ...[
                      const SizedBox(height: 12),
                      AppText(
                        'Workfolio commission (6%): ${egp(projectCommissionMinor(amount))}',
                      ),
                      AppText(
                        'Net freelancer earnings (94%): ${egp(projectNetMinor(amount))}',
                      ),
                    ],
                    const SizedBox(height: 10),
                    const AppText(
                      'Save your offer draft to review its checkout. The client must accept before real payment becomes available.',
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const AppText('Close'),
            ),
            FilledButton(
              style: WorkfolioFormDesign.primaryAction(),
              onPressed: () {
                if (!form.currentState!.validate()) return;
                if (deadline == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: AppText('Select a deadline before continuing.'),
                    ),
                  );
                  return;
                }
                Navigator.pop(
                  context,
                  OfferDraft(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    recipient: recipient,
                    title: fields['Project title']!.text.trim(),
                    description: fields['Description']!.text.trim(),
                    deliverables: fields['Deliverables']!.text.trim(),
                    terms: fields['Terms and conditions']!.text.trim(),
                    deadline: deadline!,
                    agreedMinor: parseEgpMinor(
                      fields['Agreed price (EGP)']!.text,
                    )!,
                  ),
                );
              },
              child: const AppText('Save & review payment'),
            ),
          ],
        );
      },
    ),
  );
  for (final field in fields.values) {
    field.dispose();
  }
  if (draft == null || !context.mounted) return;
  try {
    await PaymentDraftStore.instance.save(draft);
    if (context.mounted) await openPaymentCheckout(context, draft.quote);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Could not save the offer draft.')),
      );
    }
  }
}
