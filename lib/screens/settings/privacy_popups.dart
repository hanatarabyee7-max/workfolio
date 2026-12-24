import 'package:flutter/material.dart';

import '../../data/app_data.dart';
import '../../data/individual_terms.dart';
import '../../data/preview_social_store.dart';
import '../../widgets/common.dart';
import '../individual_terms_screen.dart';
import 'settings_detail_screens.dart';

enum SettingsPrivacyPopup {
  blockedUsers('blocked-users', 'Blocked users'),
  savedTalent('saved-talent', 'Saved talent'),
  savedPosts('saved-posts', 'Saved posts'),
  privacyPolicy('privacy-policy', 'Privacy Policy — Private Messages & Safety');

  const SettingsPrivacyPopup(this.slug, this.title);
  final String slug;
  final String title;

  static SettingsPrivacyPopup? fromSlug(String slug) {
    for (final popup in values) {
      if (popup.slug == slug) return popup;
    }
    return null;
  }
}

Widget buildSettingsPrivacyPopup(
  BuildContext context,
  SettingsPrivacyPopup popup, {
  ValueChanged<String>? onOpenProfile,
}) {
  if (popup == SettingsPrivacyPopup.privacyPolicy) {
    return SettingsPopup(
      title: popup.title,
      child: const TermsSections(chatPrivacyTerms),
    );
  }

  final store = PreviewSocialStore.instance;
  return SettingsPopup(
    title: popup.title,
    child: ListenableBuilder(
      listenable: store,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppText(
            'Local preview — changes are saved on this device only.',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 12),
          if (popup == SettingsPrivacyPopup.blockedUsers) ...[
            if (store.blockedUsers.isEmpty)
              const AppText('You have not blocked anyone.'),
            for (final name in store.blockedUsers)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.block),
                title: AppText(name),
                trailing: TextButton(
                  onPressed: () => store.unblock(name),
                  child: const AppText('Unblock'),
                ),
              ),
          ] else if (popup == SettingsPrivacyPopup.savedTalent) ...[
            if (store.savedTalent.isEmpty)
              const AppText('No saved talent yet.'),
            for (final name in store.savedTalent)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Avatar(
                  initials: profilesData[name]?.$4 ?? name.substring(0, 1),
                ),
                title: AppText(name),
                subtitle: AppText(profilesData[name]?.$1 ?? ''),
                onTap: onOpenProfile == null
                    ? null
                    : () => onOpenProfile(name),
                trailing: IconButton(
                  tooltip: appString(context, 'Remove saved talent'),
                  icon: const Icon(Icons.bookmark_remove_outlined),
                  onPressed: () => store.removeTalent(name),
                ),
              ),
          ] else ...[
            if (store.savedPosts.isEmpty)
              const AppText('No saved posts yet.'),
            for (final post in store.savedPosts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: AppText(post.author),
                subtitle: AppText(post.text),
                trailing: IconButton(
                  tooltip: appString(context, 'Unsave post'),
                  icon: const Icon(Icons.bookmark_remove_outlined),
                  onPressed: () => store.removePost(post.id),
                ),
              ),
          ],
        ],
      ),
    ),
  );
}
