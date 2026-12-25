import '../widgets/form_design.dart';
import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../data/preview_social_store.dart';
import '../data/profile_content_store.dart';
import '../data/opportunity_store.dart';
import '../widgets/common.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({
    super.key,
    required this.query,
    required this.onProfile,
    required this.onJobs,
    this.initialCategory,
    this.onCategoryChanged,
  });
  final String query;
  final ValueChanged<String> onProfile;
  final void Function(String, bool) onJobs;
  final String? initialCategory;
  final ValueChanged<String?>? onCategoryChanged;
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with SearchRefresh<SearchPage> {
  late final _search = TextEditingController(text: widget.query);
  static const _categories = ['All', 'Professionals', 'Companies', 'Jobs', 'Projects', 'Posts'];
  String _category(String? slug) => _categories.firstWhere(
    (value) => value.toLowerCase() == slug, orElse: () => 'All',
  );
  late String category = _category(widget.initialCategory);
  bool matches(String content) =>
      content.toLowerCase().contains(_search.text.trim().toLowerCase());
  @override
  void didUpdateWidget(covariant SearchPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != oldWidget.query) {
      _search.text = widget.query;
    }
    if (widget.initialCategory != oldWidget.initialCategory) {
      category = _category(widget.initialCategory);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final people = profilesData.entries
        .where(
          (item) => !PreviewSocialStore.instance.isBlocked(item.key) && matches('${item.key} ${item.value.$1} ${item.value.$2}'),
        )
        .toList();
    final jobs = [...jobsData, ...recentJobs]
        .where((item) => matches('${item.$1} ${item.$2} ${item.$3} ${item.$4}'))
        .toList();
    final companies = jobs.map((item) => item.$2).toSet();
    final local = OpportunityStore.instance.listings
        .where((listing) => matches(listing.searchText))
        .toList();
    bool accepts(String name) => category == 'All' || category == name;
    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Search & discovery',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            style: WorkfolioFormDesign.value(context),
            controller: _search,
            onChanged: refreshSearch,
            decoration: WorkfolioFormDesign.decoration(
              context,
              const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Professionals, skills, companies, opportunities',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final name in [
                'All',
                'Professionals',
                'Companies',
                'Jobs',
                'Projects',
                'Posts',
              ])
                ChoiceChip(
                  label: AppText(name),
                  selected: category == name,
                  onSelected: (_) {
                    setState(() => category = name);
                    widget.onCategoryChanged?.call(name == 'All' ? null : name.toLowerCase());
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (accepts('Professionals')) ...[
            const AppText(
              'Professionals',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
            ),
            if (people.isEmpty) const AppText('No professionals found.'),
            for (final person in people)
              CardBox(
                child: ListTile(
                  leading: Avatar(initials: person.value.$4),
                  title: AppText(person.key),
                  subtitle: AppText('${person.value.$1} · ${person.value.$2}'),
                  onTap: () => widget.onProfile(person.key),
                  trailing: IconButton(
                    onPressed: () => widget.onProfile(person.key),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ),
              ),
            const SizedBox(height: 16),
          ],
          if (accepts('Companies')) ...[
            const AppText(
              'Companies',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
            ),
            if (companies.isEmpty) const AppText('No companies found.'),
            for (final company in companies)
              CardBox(
                child: ListTile(
                  leading: const Icon(Icons.business),
                  title: AppText(company),
                  subtitle: const AppText('View listed opportunities'),
                  onTap: () => widget.onJobs(company, false),
                ),
              ),
            const SizedBox(height: 16),
          ],
          if (accepts('Posts')) ...[
            const AppText(
              'Posts',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
            ),
            for (final item
                in ProfileContentStore.instance.activityEntries.where(
                  (entry) => !PreviewSocialStore.instance.isBlocked(entry.author) && matches(entry.text),
                ))
              CardBox(child: AppText(item.text)),
            if (!ProfileContentStore.instance.activityEntries.any(
              (entry) => !PreviewSocialStore.instance.isBlocked(entry.author) && matches(entry.text),
            ))
              const AppText('No local posts found.'),
            const SizedBox(height: 16),
          ],
          for (final section in ['Jobs', 'Projects'])
            if (accepts(section)) ...[
              AppText(
                section == 'Jobs' ? 'Job vacancies' : 'Freelance projects',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),
              for (final listing in local.where(
                (entry) => entry.isProject == (section == 'Projects'),
              ))
                CardBox(
                  child: ListTile(
                    leading: Avatar(initials: listing.card.$6),
                    title: AppText(listing.title),
                    subtitle: AppText(
                      '${listing.author} · ${listing.priceLabel}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        widget.onJobs(listing.title, listing.isProject),
                  ),
                ),
              for (final job in jobs.where(
                (item) =>
                    (item.$4 == 'Freelance' || item.$5 == 'Project based') ==
                    (section == 'Projects'),
              ))
                CardBox(
                  child: ListTile(
                    leading: Avatar(initials: job.$6),
                    title: AppText(job.$1),
                    subtitle: AppText('${job.$2} · ${job.$3}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => widget.onJobs(job.$1, section == 'Projects'),
                  ),
                ),
              const SizedBox(height: 16),
            ],
        ],
      ),
    );
  }
}
