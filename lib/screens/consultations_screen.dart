import '../widgets/form_design.dart';
import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';
import '../widgets/common.dart';

class Consultation {
  Consultation({
    required this.subject,
    required this.category,
    required this.question,
    required this.submitted,
    this.attachment,
    this.response,
    this.responded,
  });
  final String subject, category, question;
  final DateTime submitted;
  final String? attachment;
  String? response;
  DateTime? responded;
  bool get answered => response != null;
}

class ConsultationsPage extends StatefulWidget {
  const ConsultationsPage({super.key, this.initialView, this.onViewChanged});
  final String? initialView;
  final ValueChanged<String?>? onViewChanged;
  @override
  State<ConsultationsPage> createState() => _ConsultationsPageState();
}

class _ConsultationsPageState extends State<ConsultationsPage> {
  final List<Consultation> items = [
    Consultation(
      subject: 'Updating my portfolio',
      category: 'Career guidance',
      question: 'What should I prioritize when refreshing my design portfolio?',
      submitted: DateTime(2026, 11, 26),
      response:
          'Lead with your strongest case study. Show the problem, your process, and the outcome, then keep the supporting work concise.',
      responded: DateTime(2026, 11, 28),
    ),
    Consultation(
      subject: 'Freelance contract question',
      category: 'Contracts & payments',
      question:
          'What details should I confirm before starting a freelance project?',
      submitted: DateTime(2026, 12, 2),
    ),
  ];
  bool admin = false;
  bool? filter;
  Consultation? selected;

  @override
  void initState() {
    super.initState();
    _applyView(widget.initialView);
  }

  @override
  void didUpdateWidget(covariant ConsultationsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialView != widget.initialView) {
      _applyView(widget.initialView);
    }
  }

  void _applyView(String? value) {
    admin = value == 'team' || (value?.startsWith('team-detail-') ?? false);
    final index = int.tryParse((value ?? '').split('-').last);
    selected = index != null && index >= 0 && index < items.length
        ? items[index] : null;
  }

  String? get _view {
    final item = selected;
    if (item == null) return admin ? 'team' : null;
    return '${admin ? 'team-' : ''}detail-${items.indexOf(item)}';
  }

  void _changeView(VoidCallback change) {
    setState(change);
    widget.onViewChanged?.call(_view);
  }

  @override
  Widget build(BuildContext context) {
    registerHistoryReplayer(context, 'new-consultation', (_) => _newConsultation());
    if (selected != null) return _details(selected!);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          admin
                              ? 'Admin Consultation Dashboard'
                              : 'Consultations',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color:
                                (Theme.of(context).brightness == Brightness.dark
                                ? canvas
                                : navy),
                            fontFamily: displayFont,
                          ),
                        ),
                        const SizedBox(height: 5),
                        AppText(
                          admin
                              ? 'Review questions and send a response.'
                              : 'Get guidance from the Workfolio team.',
                          style: TextStyle(
                            color:
                                (Theme.of(context).brightness == Brightness.dark
                                ? orange
                                : Colors.black54),
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _changeView(() {
                      admin = !admin;
                      filter = null;
                    }),
                    icon: Icon(
                      admin
                          ? Icons.person_outline
                          : Icons.admin_panel_settings_outlined,
                    ),
                    label: AppText(
                      admin ? 'My consultations' : 'Team dashboard',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (!admin)
                Row(
                  children: [
                    AppText(
                      'My consultations',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : ink),
                      ),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _newConsultation,
                      icon: const Icon(Icons.add),
                      label: const AppText('New consultation'),
                    ),
                  ],
                )
              else
                Wrap(
                  spacing: 8,
                  children: [
                    _filter('All', null),
                    _filter('Pending', false),
                    _filter('Answered', true),
                  ],
                ),
              const SizedBox(height: 14),
              ...items
                  .where(
                    (i) => !admin || filter == null || i.answered == filter,
                  )
                  .toList()
                  .reversed
                  .map(_card),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filter(String label, bool? value) => ChoiceChip(
    label: AppText(label),
    selected: filter == value,
    onSelected: (_) => setState(() => filter = value),
    selectedColor: Theme.of(context).brightness == Brightness.dark
        ? navy
        : const Color(0xffe5edf8),
  );
  Widget _card(Consultation item) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: GlassSurface(
      radius: 16,
      padding: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: item.answered
              ? const Color(0xffe8f4ec)
              : const Color(0xfffff0e8),
          child: Icon(
            item.answered ? Icons.check : Icons.schedule,
            color: item.answered ? Colors.green : orange,
          ),
        ),
        title: AppText(
          item.subject,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: (Theme.of(context).brightness == Brightness.dark
                ? canvas
                : ink),
          ),
        ),
        subtitle: AppText('${item.category}  ·  ${_date(item.submitted)}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _status(item.answered),
            const Icon(Icons.chevron_right, size: 19),
          ],
        ),
        onTap: () => _changeView(() => selected = item),
      ),
    ),
  );
  Widget _status(bool done) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: done ? const Color(0xffe8f4ec) : const Color(0xfffff0e8),
      borderRadius: BorderRadius.circular(20),
    ),
    child: AppText(
      done ? 'Answered' : 'Pending',
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: done ? Colors.green : const Color(0xffb95026),
      ),
    ),
  );

  Widget _details(Consultation item) {
    final response = TextEditingController();
    return StatefulBuilder(
      builder: (context, refresh) => SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: () => _changeView(() => selected = null),
                  icon: const Icon(Icons.arrow_back),
                  label: AppText(admin ? 'Dashboard' : 'My consultations'),
                ),
                Row(
                  children: [
                    Expanded(
                      child: AppText(
                        item.subject,
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          color:
                              (Theme.of(context).brightness == Brightness.dark
                              ? canvas
                              : navy),
                          fontFamily: displayFont,
                        ),
                      ),
                    ),
                    _status(item.answered),
                  ],
                ),
                const SizedBox(height: 18),
                _panel([
                  _field('Category', item.category),
                  _field('Submission date', _date(item.submitted)),
                  _field(
                    'Current status',
                    item.answered ? 'Answered' : 'Pending',
                  ),
                  _field('Original question', item.question),
                  if (item.attachment != null)
                    _field('Attachment', item.attachment!),
                ]),
                if (item.answered)
                  _panel([
                    AppText(
                      'Team response',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : navy),
                      ),
                    ),
                    const SizedBox(height: 10),
                    AppText(
                      item.response!,
                      style: TextStyle(
                        height: 1.5,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : ink),
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppText(
                      'Response date · ${_date(item.responded!)}',
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? orange
                            : Colors.black54),
                        fontSize: 12,
                      ),
                    ),
                  ])
                else ...[
                  _panel([
                    AppText(
                      admin ? 'Pending response' : 'Consultation status',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : navy),
                      ),
                    ),
                    const SizedBox(height: 8),
                    AppText(
                      admin
                          ? 'Read the question and submit a response below.'
                          : 'The team has not answered yet.',
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? orange
                            : Colors.black54),
                      ),
                    ),
                  ]),
                  if (admin)
                    _panel([
                      AppText(
                        'Write a response',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color:
                              (Theme.of(context).brightness == Brightness.dark
                              ? canvas
                              : navy),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        style: WorkfolioFormDesign.value(context),
                        controller: response,
                        minLines: 4,
                        maxLines: 8,
                        decoration: WorkfolioFormDesign.decoration(
                          context,
                          InputDecoration(
                            hintText: appString(context, 'Type your response...'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: () {
                            if (response.text.trim().isEmpty) {
                              return;
                            }
                            setState(() {
                              item.response = response.text.trim();
                              item.responded = DateTime.now();
                            });
                          },
                          icon: const Icon(Icons.send),
                          label: const AppText('Submit response'),
                        ),
                      ),
                    ]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel(List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: GlassSurface(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );
  Widget _field(String title, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          title,
          style: TextStyle(
            fontSize: 12,
            color: (Theme.of(context).brightness == Brightness.dark
                ? orange
                : Colors.black54),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        AppText(
          value,
          style: TextStyle(
            color: (Theme.of(context).brightness == Brightness.dark
                ? canvas
                : ink),
            height: 1.45,
          ),
        ),
      ],
    ),
  );
  Future<void> _newConsultation() async {
    final result = await showHistoryDialog<Consultation>(
      historyName: 'new-consultation',
      context: context,
      builder: (_) => const _NewDialog(),
    );
    if (result != null && mounted) setState(() => items.add(result));
  }

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class _NewDialog extends StatefulWidget {
  const _NewDialog();
  @override
  State<_NewDialog> createState() => _NewDialogState();
}

class _NewDialogState extends State<_NewDialog> {
  final subject = TextEditingController(), question = TextEditingController();
  final categories = const [
    'Career guidance',
    'Contracts & payments',
    'Profile & portfolio',
    'Platform support',
    'Other',
  ];
  String category = 'Career guidance';
  String? attachment;
  @override
  void dispose() {
    subject.dispose();
    question.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: WorkfolioFormDesign.panel(context),
    surfaceTintColor: Colors.transparent,
    title: const AppText('New consultation'),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WorkfolioFormDesign.dropdown(
              context,
              DropdownButtonFormField<String>(
                style: WorkfolioFormDesign.value(context),
                isExpanded: true,
                focusColor: Colors.transparent,
                initialValue: category,
                decoration: WorkfolioFormDesign.decoration(
                  context,
                  InputDecoration(
                    labelText: appString(context, 'Category'),
                  ),
                ),
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: AppText(c)))
                    .toList(),
                onChanged: (v) => setState(() => category = v!),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              style: WorkfolioFormDesign.value(context),
              controller: subject,
              decoration: WorkfolioFormDesign.decoration(
                context,
                InputDecoration(
                  labelText: appString(context, 'Subject'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              style: WorkfolioFormDesign.value(context),
              controller: question,
              minLines: 4,
              maxLines: 7,
              decoration: WorkfolioFormDesign.decoration(
                context,
                InputDecoration(
                  labelText: appString(context, 'Your question'),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => setState(
                  () => attachment = attachment == null
                      ? 'Attached document'
                      : null,
                ),
                icon: Icon(
                  attachment == null ? Icons.attach_file : Icons.close,
                ),
                label: AppText(attachment ?? 'Add attachment'),
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const AppText('Cancel'),
      ),
      FilledButton(
        style: WorkfolioFormDesign.primaryAction(),
        onPressed: () {
          if (subject.text.trim().isEmpty || question.text.trim().isEmpty) {
            return;
          }
          Navigator.pop(
            context,
            Consultation(
              subject: subject.text.trim(),
              category: category,
              question: question.text.trim(),
              submitted: DateTime.now(),
              attachment: attachment,
            ),
          );
        },
        child: const AppText('Submit request'),
      ),
    ],
  );
}
