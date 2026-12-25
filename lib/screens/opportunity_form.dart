import '../widgets/form_design.dart';
import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';

import '../data/account_store.dart';
import '../data/business_suite.dart';
import '../data/opportunity_store.dart';
import '../data/payment_data.dart';
import '../widgets/common.dart';

Future<OpportunityListing?> showOpportunityForm(
  BuildContext context, {
  bool initialProject = false,
}) async {
  if (!OpportunityStore.instance.canPublish) return null;
  return showHistoryDialog<OpportunityListing>(
    historyName: 'opportunity-form',
    context: context,
    builder: (_) => _OpportunityDialog(initialProject: initialProject),
  );
}

class OpportunityPostingButton extends StatelessWidget {
  const OpportunityPostingButton({
    super.key,
    this.initialProject = false,
    this.onPublished,
    this.hero = false,
  });
  final bool initialProject, hero;
  final ValueChanged<OpportunityListing>? onPublished;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      AccountStore.instance,
      OpportunityStore.instance,
    ]),
    builder: (context, _) {
      final account = AccountStore.instance;
      if (account.accountType != 'Hirer' &&
          !account.companySubscriptionActive) {
        return const SizedBox.shrink();
      }
      final remaining = OpportunityStore.instance.remainingWeeklyOffers;
      final allowed = OpportunityStore.instance.canPublish;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.icon(
            key: const ValueKey('post-opportunity'),
            onPressed: !allowed
                ? null
                : () async {
                    final listing = await showOpportunityForm(
                      context,
                      initialProject: initialProject,
                    );
                    if (listing == null || !context.mounted) return;
                    onPublished?.call(listing);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: AppText(
                          'Opportunity posted locally. It is visible in Jobs on this device.',
                        ),
                      ),
                    );
                  },
            style: hero
                ? FilledButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  )
                : null,
            icon: Icon(allowed ? Icons.add : Icons.lock_outline),
            label: AppText(
              allowed
                  ? 'Post an opportunity'
                  : account.canPublishOpportunities
                  ? 'Weekly limit reached'
                  : 'Verify to post',
            ),
          ),
          if (remaining != null && account.isVerified)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: AppText(
                '$remaining of $freeRecruiterWeeklyOfferLimit offers remaining this week',
                style: TextStyle(
                  fontSize: 12,
                  color: hero ? Colors.white : null,
                ),
              ),
            ),
          if (account.companySubscriptionActive)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: AppText(
                'Unlimited offers · Business Suite Pro',
                style: TextStyle(
                  fontSize: 12,
                  color: hero ? Colors.white : null,
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _OpportunityDialog extends StatefulWidget {
  const _OpportunityDialog({required this.initialProject});
  final bool initialProject;
  @override
  State<_OpportunityDialog> createState() => _OpportunityDialogState();
}

class _OpportunityDialogState extends State<_OpportunityDialog> {
  final _form = GlobalKey<FormState>();
  final _fields = {
    for (final label in [
      'title',
      'description',
      'skills',
      'price',
      'deliverables',
      'requirements',
      'experience',
      'employment',
      'location',
    ])
      label: TextEditingController(),
  };
  late bool isProject = widget.initialProject;
  String category = 'Graphic design';
  String salaryPeriod = 'Monthly';
  DateTime? deadline;
  bool saving = false;
  String? formError;
  int? get amount => parseEgpMinor(_fields['price']!.text);
  String text(String key) => _fields[key]!.text.trim();

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (saving || !OpportunityStore.instance.canPublish || amount == null) {
      return;
    }
    if (!_form.currentState!.validate()) return;
    if (deadline == null) {
      setState(() => formError = 'Select a deadline before publishing.');
      return;
    }
    setState(() {
      saving = true;
      formError = null;
    });
    try {
      final listing = await OpportunityStore.instance.publish(
        title: text('title'),
        description: text('description'),
        category: category,
        skills: text('skills'),
        deadline: deadline!,
        isProject: isProject,
        price: text('price'),
        deliverables: isProject ? text('deliverables') : '',
        requirements: text('requirements'),
        experience: isProject ? '' : text('experience'),
        employmentType: isProject ? '' : text('employment'),
        location: text('location'),
        salaryPeriod: salaryPeriod,
      );
      if (!mounted) return;
      if (listing != null) {
        Navigator.pop(context, listing);
      } else {
        setState(
          () => formError =
              'Could not publish. Check verification, pricing and required fields.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => formError = 'Could not save the opportunity. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget _field(
    String key,
    String label, {
    int lines = 1,
    bool required = true,
    String? hint,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      style: WorkfolioFormDesign.value(context),
      key: ValueKey('opportunity-$key'),
      controller: _fields[key],
      maxLines: lines,
      decoration: WorkfolioFormDesign.decoration(
        context,
        InputDecoration(
          labelText: appString(context, label),
          hintText: hint,
        ),
      ),
      validator: (value) {
        if (required && (value ?? '').trim().isEmpty) return 'Required';
        if (key == 'description' && (value ?? '').trim().length < 10) {
          return 'Add a little more detail';
        }
        return null;
      },
    ),
  );

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: WorkfolioFormDesign.panel(context),
    surfaceTintColor: Colors.transparent,
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: ListenableBuilder(
          listenable: AccountStore.instance,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: AppText(
                      'Publish an opportunity',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        fontFamily: displayFont,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: AppText('Job vacancy')),
                  ButtonSegment(
                    value: true,
                    label: AppText('Freelance project'),
                  ),
                ],
                selected: {isProject},
                onSelectionChanged: saving
                    ? null
                    : (values) => setState(() {
                        isProject = values.first;
                        _fields['price']!.clear();
                        formError = null;
                      }),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _field(
                          'title',
                          isProject ? 'Project title' : 'Job title',
                        ),
                        WorkfolioFormDesign.dropdown(
                          context,
                          DropdownButtonFormField<String>(
                            style: WorkfolioFormDesign.value(context),
                            isExpanded: true,
                            focusColor: Colors.transparent,
                            initialValue: category,
                            decoration: WorkfolioFormDesign.decoration(
                              context,
                              const InputDecoration(
                                labelText: 'Specialty',
                              ),
                            ),
                            items:
                                [
                                      'Graphic design',
                                      'UI / UX design',
                                      'Illustration',
                                      'Motion design',
                                      'Photography',
                                      'Writing',
                                      'Marketing',
                                      'Development',
                                      'Other',
                                    ]
                                    .map(
                                      (value) => DropdownMenuItem(
                                        value: value,
                                        child: AppText(value),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (value) {
                              if (value != null) setState(() => category = value);
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                        _field(
                          'description',
                          isProject ? 'Project description' : 'Job description',
                          lines: 3,
                        ),
                        _field('skills', 'Required skills'),
                        TextFormField(
                          style: WorkfolioFormDesign.value(context),
                          key: const ValueKey('opportunity-price'),
                          controller: _fields['price'],
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: WorkfolioFormDesign.decoration(
                            context,
                            InputDecoration(
                              labelText: appString(
                                context,
                                isProject
                                    ? 'Total project fee (EGP) · Required'
                                    : 'Salary (EGP) · Required',
                              ),
                              hintText: 'e.g. 5000',
                              prefixText: 'EGP ',
                            ),
                          ),
                          validator: (value) =>
                              parseEgpMinor(value ?? '') == null
                              ? 'Enter a valid positive price'
                              : null,
                        ),
                        const SizedBox(height: 8),
                        if (!isProject) ...[
                          WorkfolioFormDesign.dropdown(
                            context,
                            DropdownButtonFormField<String>(
                              style: WorkfolioFormDesign.value(context),
                              isExpanded: true,
                              focusColor: Colors.transparent,
                              initialValue: salaryPeriod,
                              decoration: WorkfolioFormDesign.decoration(
                                context,
                                const InputDecoration(
                                  labelText: 'Salary period',
                                ),
                              ),
                              items: ['Monthly', 'Hourly', 'Weekly', 'Yearly']
                                  .map(
                                    (value) => DropdownMenuItem(
                                      value: value,
                                      child: AppText(value),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => salaryPeriod = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (isProject && amount != null) ...[
                          AppText('Total project fee: ${egp(amount!)}'),
                          AppText(
                            'Workfolio commission (6%): ${egp(projectCommissionMinor(amount!))}',
                          ),
                          AppText(
                            'Freelancer net earnings (94%): ${egp(projectNetMinor(amount!))}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (isProject) ...[
                          _field(
                            'deliverables',
                            'Expected deliverables',
                            lines: 2,
                          ),
                          _field(
                            'requirements',
                            'Additional requirements',
                            lines: 2,
                            required: false,
                          ),
                          _field('location', 'Work location', required: false),
                        ] else ...[
                          _field('experience', 'Experience level'),
                          _field('employment', 'Employment type'),
                          _field('location', 'Work location'),
                          _field(
                            'requirements',
                            'Application requirements',
                            lines: 2,
                          ),
                          const AppText(
                            'Sponsored placement is optional and purchased separately after publishing.',
                          ),
                        ],
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final now = DateUtilsLocal.today();
                            final picked = await showHistoryDatePicker(
                              context: context,
                              initialDate: deadline ?? now,
                              firstDate: now,
                              lastDate: now.add(const Duration(days: 730)),
                            );
                            if (picked != null && mounted) {
                              setState(() => deadline = picked);
                            }
                          },
                          icon: const Icon(Icons.calendar_month),
                          label: AppText(
                            deadline == null
                                ? (isProject
                                      ? 'Project deadline'
                                      : 'Application deadline')
                                : MaterialLocalizations.of(
                                    context,
                                  ).formatMediumDate(deadline!),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const AppText(
                          'Local preview: listings are stored on this device until a backend is connected.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (!AccountStore.instance.canPublishOpportunities)
                const AppText(
                  'Only verified individual Hirers and active Business Suite Pro companies can post opportunities.',
                  style: TextStyle(color: orange),
                )
              else if (!OpportunityStore.instance.canPublish)
                const AppText(
                  'Your weekly offer limit has been reached.',
                  style: TextStyle(color: orange),
                )
              else if (amount == null)
                const AppText(
                  'Enter a valid price to enable publishing.',
                  style: TextStyle(color: orange),
                ),
              if (formError != null)
                AppText(formError!, style: const TextStyle(color: orange)),
              const SizedBox(height: 10),
              FilledButton(
                style: WorkfolioFormDesign.primaryAction(),
                key: const ValueKey('publish-opportunity'),
                onPressed:
                    saving ||
                        amount == null ||
                        !OpportunityStore.instance.canPublish
                    ? null
                    : _submit,
                child: AppText(saving ? 'Publishing…' : 'Publish opportunity'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
