import 'form_design.dart';
import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';

import 'common.dart';

Future<String?> chooseProfileOption(
  BuildContext context, {
  required String title,
  required List<String> options,
  String? selected,
  String Function(String)? label,
  bool allowCustom = false,
}) => showHistoryDialog<String>(
  historyName: 'profile-option',
  context: context,
  builder: (_) => _ProfileOptionDialog(
    title: title,
    options: options,
    selected: selected,
    label: label,
    allowCustom: allowCustom,
  ),
);

class _ProfileOptionDialog extends StatefulWidget {
  const _ProfileOptionDialog({
    required this.title,
    required this.options,
    this.selected,
    this.label,
    required this.allowCustom,
  });
  final String title;
  final List<String> options;
  final String? selected;
  final String Function(String)? label;
  final bool allowCustom;
  @override
  State<_ProfileOptionDialog> createState() => _ProfileOptionDialogState();
}

class _ProfileOptionDialogState extends State<_ProfileOptionDialog> {
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String display(String item) => widget.label?.call(item) ?? item;
  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim();
    final filtered = widget.options
        .where(
          (value) => display(value).toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    return AlertDialog(
      backgroundColor: WorkfolioFormDesign.panel(context),
      surfaceTintColor: Colors.transparent,
      title: AppText(widget.title),
      content: SizedBox(
        width: 480,
        height: 420,
        child: Column(
          children: [
            TextField(
              style: WorkfolioFormDesign.value(context),
              controller: _search,
              autofocus: !isPhone(context),
              onChanged: (_) => setState(() {}),
              decoration: WorkfolioFormDesign.decoration(
                context,
                const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  labelText: 'Search',
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (_, index) => ListTile(
                  title: AppText(display(filtered[index])),
                  trailing: widget.selected == filtered[index]
                      ? const Icon(Icons.check, color: sky)
                      : null,
                  onTap: () => Navigator.pop(context, filtered[index]),
                ),
              ),
            ),
            if (widget.allowCustom &&
                query.isNotEmpty &&
                !widget.options.any(
                  (item) => display(item).toLowerCase() == query.toLowerCase(),
                ))
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, query),
                icon: const Icon(Icons.add),
                label: Text('Use "$query"', overflow: TextOverflow.ellipsis),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const AppText('Cancel'),
        ),
      ],
    );
  }
}

Future<Set<String>?> chooseProfileSkills(
  BuildContext context,
  List<String> options,
  Set<String> selected,
) => showHistoryDialog<Set<String>>(
  historyName: 'skills-picker',
  context: context,
  builder: (_) => _SkillDialog(options: options, selected: selected),
);

class _SkillDialog extends StatefulWidget {
  const _SkillDialog({required this.options, required this.selected});
  final List<String> options;
  final Set<String> selected;
  @override
  State<_SkillDialog> createState() => _SkillDialogState();
}

class _SkillDialogState extends State<_SkillDialog> {
  final _search = TextEditingController();
  late final _selected = {...widget.selected};
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final filtered = {
      ...widget.options,
      ..._selected,
    }.where((item) => item.toLowerCase().contains(query)).toList();
    return AlertDialog(
      backgroundColor: WorkfolioFormDesign.panel(context),
      surfaceTintColor: Colors.transparent,
      title: AppText('Select skills (${_selected.length})'),
      content: SizedBox(
        width: 480,
        height: 440,
        child: Column(
          children: [
            TextField(
              style: WorkfolioFormDesign.value(context),
              controller: _search,
              autofocus: !isPhone(context),
              onChanged: (_) => setState(() {}),
              decoration: WorkfolioFormDesign.decoration(
                context,
                const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  labelText: 'Search skills',
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (_, i) => CheckboxListTile(
                  value: _selected.contains(filtered[i]),
                  title: AppText(filtered[i]),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (checked) => setState(() {
                    if (checked == true) {
                      _selected.add(filtered[i]);
                    } else {
                      _selected.remove(filtered[i]);
                    }
                  }),
                ),
              ),
            ),
            if (query.isNotEmpty &&
                !filtered.any((s) => s.toLowerCase() == query))
              TextButton.icon(
                onPressed: () => setState(() {
                  _selected.add(_search.text.trim());
                  _search.clear();
                }),
                icon: const Icon(Icons.add),
                label: const AppText('Add custom skill'),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const AppText('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _selected),
          child: const AppText('Done'),
        ),
      ],
    );
  }
}
