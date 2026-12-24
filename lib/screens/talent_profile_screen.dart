import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';
import '../widgets/common.dart';
import '../widgets/follow_button.dart';
import '../data/app_data.dart';
import '../data/preview_social_store.dart';
import 'project_workspace_screen.dart';

class TalentProfile extends StatelessWidget {
  const TalentProfile({
    super.key,
    required this.name,
    required this.onMessage,
    required this.onBack,
  });
  final String name;
  final VoidCallback onMessage, onBack;
  Future<void> _confirmBlock(BuildContext context) async {
    final confirmed = await showHistoryDialog<bool>(
      historyName: 'block-confirmation',
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AppText('Block user?'),
        content: const AppText(
          'This hides the user in the local preview only. Live blocking requires the backend.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const AppText('Block'),
          ),
        ],
      ),
    );
    if (confirmed == true) await PreviewSocialStore.instance.block(name);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: PreviewSocialStore.instance,
    builder: (context, _) {
      final store = PreviewSocialStore.instance;
      if (store.isBlocked(name)) {
        return PageFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back),
                label: const AppText('Back to talent'),
              ),
              CardBox(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const AppText('This user is blocked in the local preview.'),
                  TextButton(
                    onPressed: () => store.unblock(name),
                    child: const AppText('Unblock'),
                  ),
                ],
              )),
            ],
          ),
        );
      }
      return _profile(context, store);
    },
  );

  Widget _profile(BuildContext context, PreviewSocialStore store) {
    registerHistoryReplayer(context, 'official-offer-draft', (_) =>
        showOfferDraft(context, name));
    final entry = profilesData[name] ?? profilesData.values.first;
    return PageFrame(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              label: const AppText('Back to talent'),
            ),
          ),
          const SizedBox(height: 8),
          CardBox(
            padding: const EdgeInsets.all(26),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Avatar(initials: entry.$4, size: 82),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              fontFamily: displayFont,
                              fontFamilyFallback: const ['Roboto', 'Arial'],
                              color:
                                  (Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? canvas
                                  : navy),
                            ),
                          ),
                          const SizedBox(height: 3),
                          AppText(
                            entry.$1,
                            style: TextStyle(
                              fontSize: 15,
                              color:
                                  (Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? canvas
                                  : ink),
                            ),
                          ),
                          const SizedBox(height: 8),
                          AppText(
                            '${entry.$2}  ·  ${entry.$3}',
                            style: TextStyle(
                              color:
                                  (Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? orange
                                  : Colors.black54),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Chip(label: AppText('Available')),
                  ],
                ),
                const SizedBox(height: 22),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppText(
                    'About',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      fontFamily: displayFont,
                      fontFamilyFallback: const ['Roboto', 'Arial'],
                      color: (Theme.of(context).brightness == Brightness.dark
                          ? canvas
                          : navy),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  entry.$5,
                  style: TextStyle(
                    height: 1.55,
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : ink),
                  ),
                ),
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppText(
                    'Skills',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      fontFamily: displayFont,
                      fontFamilyFallback: const ['Roboto', 'Arial'],
                      color: (Theme.of(context).brightness == Brightness.dark
                          ? canvas
                          : navy),
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Tag('Figma'),
                      Tag('Art direction'),
                      Tag('Prototyping'),
                      Tag('Brand systems'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: onMessage,
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const AppText('Message'),
                    ),
                    FollowButton(profileName: name),
                    FilledButton.tonalIcon(
                      onPressed: () => showOfferDraft(context, name),
                      icon: const Icon(Icons.work_outline_rounded),
                      label: const AppText('Hire'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => store.toggleTalent(name),
                      icon: Icon(store.isTalentSaved(name)
                          ? Icons.bookmark
                          : Icons.bookmark_border),
                      label: AppText(store.isTalentSaved(name) ? 'Saved' : 'Save'),
                    ),
                    TextButton.icon(
                      onPressed: () => _confirmBlock(context),
                      icon: const Icon(Icons.block),
                      label: const AppText('Block'),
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
                AppText(
                  'Selected work',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: displayFont,
                    fontFamilyFallback: const ['Roboto', 'Arial'],
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : navy),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (final c in const [
                      Color(0xffefc18e),
                      Color(0xffafd0d6),
                      Color(0xffe9b3a4),
                    ])
                      Expanded(
                        child: Container(
                          height: 130,
                          margin: const EdgeInsets.only(right: 9),
                          decoration: BoxDecoration(
                            color: c,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            Icons.auto_awesome,
                            color:
                                (Theme.of(context).brightness == Brightness.dark
                                        ? sky
                                        : Colors.white)
                                    .withValues(alpha: .8),
                            size: 35,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
