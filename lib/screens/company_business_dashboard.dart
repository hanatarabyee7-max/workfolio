import '../widgets/form_design.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/payment_data.dart';
import 'package:file_picker/file_picker.dart';

import '../data/account_store.dart';
import '../data/preview_social_store.dart';
import '../data/app_data.dart';
import '../widgets/common.dart';
import 'opportunity_form.dart';
import 'project_workspace_screen.dart';

class CompanyBusinessDashboard extends StatefulWidget {
  const CompanyBusinessDashboard({
    super.key,
    required this.onTalent,
    required this.onWorkspace,
  });
  final ValueChanged<String> onTalent;
  final VoidCallback onWorkspace;
  @override
  State<CompanyBusinessDashboard> createState() =>
      _CompanyBusinessDashboardState();
}

class _CompanyBusinessDashboardState extends State<CompanyBusinessDashboard> {
  _TeamRequest? request;
  List<Map<String, dynamic>> contracts = [];
  String get _contractsKey =>
      'company_team_contract_drafts_${AccountStore.instance.accountEmail.toLowerCase()}';
  @override
  void initState() {
    super.initState();
    _loadContracts();
  }

  Future<void> _loadContracts() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = (prefs.getStringList(_contractsKey) ?? [])
        .map((item) => jsonDecode(item) as Map<String, dynamic>)
        .toList();
    if (mounted) setState(() => contracts = saved);
  }

  Future<void> _requestTeam() async {
    if (!AccountStore.instance.companySubscriptionActive) return;
    final result = await showHistoryDialog<_TeamRequest>(
      historyName: 'team-request',
      context: context,
      builder: (_) => const _TeamRequestDialog(),
    );
    if (result != null && mounted) setState(() => request = result);
  }

  Future<void> _prepareTeamContract() async {
    final team = request;
    if (team == null ||
        !AccountStore.instance.companySubscriptionActive ||
        team.matches.isEmpty) {
      return;
    }
    final draft = await showHistoryDialog<Map<String, dynamic>>(
      historyName: 'team-contract',
      context: context,
      builder: (_) => _TeamContractDialog(team: team),
    );
    if (draft == null ||
        !mounted ||
        !AccountStore.instance.companySubscriptionActive) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final next = [draft, ...contracts];
    if (await prefs.setStringList(
          _contractsKey,
          next.map(jsonEncode).toList(),
        ) &&
        mounted) {
      setState(() => contracts = next);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Team contract draft saved locally.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AccountStore.instance.companySubscriptionActive) {
      return const PageFrame(
        child: AppText(
          'Business Suite Pro requires an active company subscription.',
        ),
      );
    }
    registerHistoryReplayer(context, 'team-request', (_) => _requestTeam());
    registerHistoryReplayer(context, 'team-contract', (_) => _prepareTeamContract());
    registerHistoryReplayer(context, 'official-offer-draft', (payload) =>
        showOfferDraft(context, payload as String));
    final team = request;
    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Chip(
                  avatar: Icon(Icons.verified, color: sky),
                  label: AppText('Business Suite Pro'),
                ),
                AppText(
                  AccountStore.instance.companyName.isEmpty
                      ? 'Company dashboard'
                      : '${AccountStore.instance.companyName} dashboard',
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    fontFamily: displayFont,
                  ),
                ),
                const SizedBox(height: 8),
                const AppText(
                  'Manage recruitment, discover candidates and assemble project teams.',
                ),
                const SizedBox(height: 15),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    const OpportunityPostingButton(),
                    OutlinedButton.icon(
                      onPressed: _requestTeam,
                      icon: const Icon(Icons.groups_outlined),
                      label: const AppText('Request a full team'),
                    ),
                    OutlinedButton.icon(
                      onPressed: widget.onWorkspace,
                      icon: const Icon(Icons.work_outline),
                      label: const AppText('Hiring workspace'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText(
                  'Recruitment pipeline',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    for (final stage in [
                      'Applications',
                      'Shortlisted',
                      'Interviews',
                      'Offers',
                      'Hired',
                    ])
                      SizedBox(
                        width: 150,
                        child: CardBox(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(stage),
                              const AppText(
                                '—',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                const AppText(
                  'Live recruitment counts require connected application and candidate records.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText(
                  'Talent recommendations',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const AppText(
                  'Browse the existing talent catalog. Live personalized recommendations require candidate availability and backend data.',
                ),
                for (final person in profilesData.entries.where((item) => !PreviewSocialStore.instance.isBlocked(item.key)))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Avatar(initials: person.value.$4),
                    title: AppText(person.key),
                    subtitle: AppText(person.value.$1),
                    trailing: IconButton(
                      onPressed: () => widget.onTalent(person.key),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText(
                  'Project team matching',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const AppText(
                  'Upload a project brief, select the roles you need and preview a recommended team.',
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _requestTeam,
                  icon: const Icon(Icons.group_add_outlined),
                  label: const AppText('Create team request'),
                ),
                if (team != null) ...[
                  const Divider(height: 25),
                  AppText(
                    team.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  AppText(team.description),
                  if (team.files.isNotEmpty)
                    AppText('Attached briefs: ${team.files.join(', ')}'),
                  const SizedBox(height: 10),
                  const AppText(
                    'Suggested team · local catalog preview',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (team.matches.isEmpty)
                    const AppText(
                      'No matching roles were found in the local catalog.',
                    ),
                  for (final item in team.matches)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Avatar(initials: item.value.$4),
                      title: AppText(item.key),
                      subtitle: AppText(item.value.$1),
                      trailing: OutlinedButton(
                        onPressed: () => showOfferDraft(context, item.key),
                        child: const AppText('Hire'),
                      ),
                    ),
                  if (team.matches.isNotEmpty)
                    OutlinedButton.icon(
                      onPressed: _prepareTeamContract,
                      icon: const Icon(Icons.description_outlined),
                      label: const AppText('Prepare full team contract'),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText(
                  'Team contract drafts',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (contracts.isEmpty)
                  const AppText('No team contracts drafted yet.'),
                for (final contract in contracts) ...[
                  const Divider(),
                  AppText(
                    contract['title'] as String,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  AppText((contract['members'] as List<dynamic>).join(', ')),
                  AppText(egp(contract['amountMinor'] as int)),
                  AppText(
                    'Deadline: ${MaterialLocalizations.of(context).formatMediumDate(DateTime.parse(contract['deadline'] as String))}',
                  ),
                  const Chip(label: AppText('Draft · not signed')),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamRequest {
  const _TeamRequest({
    required this.title,
    required this.description,
    required this.roles,
    required this.files,
  });
  final String title, description;
  final Set<String> roles;
  final List<String> files;
  List<MapEntry<String, (String, String, String, String, String)>>
  get matches => profilesData.entries
      .where((item) => !PreviewSocialStore.instance.isBlocked(item.key) && roles.contains(item.value.$1))
      .toList();
}

class _TeamRequestDialog extends StatefulWidget {
  const _TeamRequestDialog();
  @override
  State<_TeamRequestDialog> createState() => _TeamRequestDialogState();
}

class _TeamRequestDialogState extends State<_TeamRequestDialog> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController();
  final description = TextEditingController();
  final Set<String> roles = {};
  List<String> files = [];
  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: WorkfolioFormDesign.panel(context),
    surfaceTintColor: Colors.transparent,
    title: const AppText('Project team request'),
    content: SizedBox(
      width: 500,
      child: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                style: WorkfolioFormDesign.value(context),
                controller: title,
                decoration: WorkfolioFormDesign.decoration(
                  context,
                  const InputDecoration(
                    labelText: 'Project title',
                  ),
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                style: WorkfolioFormDesign.value(context),
                controller: description,
                maxLines: 3,
                decoration: WorkfolioFormDesign.decoration(
                  context,
                  const InputDecoration(
                    labelText: 'Project brief and required deliverables',
                  ),
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              const AppText(
                'Roles needed',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final role
                      in profilesData.values.map((item) => item.$1).toSet())
                    FilterChip(
                      label: Text(role),
                      selected: roles.contains(role),
                      onSelected: (value) => setState(() {
                        if (value) {
                          roles.add(role);
                        } else {
                          roles.remove(role);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final selection = await FilePicker.platform.pickFiles(
                    allowMultiple: true,
                    withData: false,
                  );
                  if (mounted && selection != null) {
                    setState(
                      () => files = selection.files
                          .map((file) => file.name)
                          .toList(),
                    );
                  }
                },
                icon: const Icon(Icons.upload_file),
                label: const AppText('Attach project brief'),
              ),
              for (final file in files) Text(file),
              const SizedBox(height: 8),
              const AppText(
                'Local preview: file names and matching use the existing catalog, not a live recommendation service.',
              ),
            ],
          ),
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
        onPressed: roles.isEmpty
            ? null
            : () {
                if (form.currentState!.validate()) {
                  Navigator.pop(
                    context,
                    _TeamRequest(
                      title: title.text.trim(),
                      description: description.text.trim(),
                      roles: Set.of(roles),
                      files: List.of(files),
                    ),
                  );
                }
              },
        child: const AppText('Recommend team'),
      ),
    ],
  );
}

class _TeamContractDialog extends StatefulWidget {
  const _TeamContractDialog({required this.team});
  final _TeamRequest team;
  @override
  State<_TeamContractDialog> createState() => _TeamContractDialogState();
}

class _TeamContractDialogState extends State<_TeamContractDialog> {
  final form = GlobalKey<FormState>();
  final budget = TextEditingController();
  final terms = TextEditingController();
  late final scope = TextEditingController(text: widget.team.description);
  DateTime? deadline;
  @override
  void dispose() {
    budget.dispose();
    terms.dispose();
    scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: WorkfolioFormDesign.panel(context),
    surfaceTintColor: Colors.transparent,
    title: const AppText('Full team contract'),
    content: SizedBox(
      width: 530,
      child: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(
                widget.team.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              for (final item in widget.team.matches)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Avatar(initials: item.value.$4),
                  title: Text(item.key),
                  subtitle: Text(item.value.$1),
                ),
              TextFormField(
                style: WorkfolioFormDesign.value(context),
                controller: scope,
                maxLines: 3,
                decoration: WorkfolioFormDesign.decoration(
                  context,
                  const InputDecoration(
                    labelText: 'Scope and deliverables',
                  ),
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                style: WorkfolioFormDesign.value(context),
                controller: budget,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: WorkfolioFormDesign.decoration(
                  context,
                  const InputDecoration(
                    labelText: 'Total team contract budget (EGP)',
                  ),
                ),
                validator: (value) => parseEgpMinor(value ?? '') == null
                    ? 'Enter a valid positive amount'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                style: WorkfolioFormDesign.value(context),
                controller: terms,
                maxLines: 3,
                decoration: WorkfolioFormDesign.decoration(
                  context,
                  const InputDecoration(
                    labelText: 'Contract terms and responsibilities',
                  ),
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final now = DateTime.now();
                  final result = await showHistoryDatePicker(
                    context: context,
                    initialDate: deadline ?? now,
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 730)),
                  );
                  if (result != null && mounted) {
                    setState(() => deadline = result);
                  }
                },
                icon: const Icon(Icons.calendar_today),
                label: AppText(
                  deadline == null
                      ? 'Select contract deadline'
                      : MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(deadline!),
                ),
              ),
              const SizedBox(height: 8),
              const AppText(
                'This is a local contract draft. Team members must accept and sign through the connected service before a contract is binding or payable.',
              ),
            ],
          ),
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
        onPressed: deadline == null
            ? null
            : () {
                if (form.currentState!.validate()) {
                  Navigator.pop(context, <String, dynamic>{
                    'title': widget.team.title,
                    'scope': scope.text.trim(),
                    'members': widget.team.matches
                        .map((item) => item.key)
                        .toList(),
                    'amountMinor': parseEgpMinor(budget.text)!,
                    'terms': terms.text.trim(),
                    'deadline': deadline!.toIso8601String(),
                  });
                }
              },
        child: const AppText('Save contract draft'),
      ),
    ],
  );
}
