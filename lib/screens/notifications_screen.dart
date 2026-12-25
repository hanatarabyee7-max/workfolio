import 'package:flutter/material.dart';

import '../data/activity_store.dart';
import '../widgets/common.dart';
import '../widgets/notification_permission.dart';
import 'package:flutter/foundation.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  IconData _iconFor(String kind) => switch (kind) {
    'like' => Icons.favorite_rounded,
    'repost' => Icons.repeat_rounded,
    'follow' => Icons.person_add_alt_1_rounded,
    'comment' => Icons.mode_comment_rounded,
    'comment_reply' => Icons.reply_rounded,
    'comment_reaction' => Icons.add_reaction_rounded,
    _ => Icons.notifications_rounded,
  };

  String _timeAgo(DateTime time) {
    final elapsed = DateTime.now().difference(time);
    if (elapsed.inMinutes < 1) return 'now';
    if (elapsed.inHours < 1) return '${elapsed.inMinutes}m';
    if (elapsed.inDays < 1) return '${elapsed.inHours}h';
    if (elapsed.inDays < 7) return '${elapsed.inDays}d';
    return '${time.day}/${time.month}/${time.year}';
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final store = ActivityStore.instance;

    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  'Notifications',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    fontFamily: displayFont,
                    fontFamilyFallback: const ['Roboto', 'Arial'],
                    color: dark ? canvas : navy,
                  ),
                ),
              ),
              TextButton(
                onPressed: store.markAllRead,
                child: const AppText('Mark all read'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppText(
            'Likes, reposts, comments, reactions, follows, and more.',
            style: TextStyle(color: dark ? orange : Colors.black54),
          ),
          if (kIsWeb) TextButton.icon(
            onPressed: () async {
              try {
                final status = await requestNotificationAccess();
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: AppText(notificationStatusMessage(status))));
              } catch (_) {
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: AppText('Could not enable notifications.')));
              }
            },
            icon: const Icon(Icons.notifications_active_outlined),
            label: const AppText('Enable browser notifications'),
          ),
          const SizedBox(height: 18),
          ValueListenableBuilder<List<ActivityNotification>>(
            valueListenable: store.notifications,
            builder: (context, items, _) {
              if (items.isEmpty) {
                return const CardBox(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(child: AppText('You’re all caught up.')),
                  ),
                );
              }

              return Column(
                children: [
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassSurface(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: ListTile(
                            tileColor: Colors.transparent,
                            leading: CircleAvatar(
                              backgroundColor: item.kind == 'like'
                                  ? orange.withValues(alpha: .14)
                                  : sky.withValues(alpha: .2),
                              child: Icon(
                                _iconFor(item.kind),
                                color: item.kind == 'like' ? orange : navy,
                              ),
                            ),
                            title: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: appString(context, item.actor),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' ${appString(context, item.message)}',
                                  ),
                                ],
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: AppText(_timeAgo(item.createdAt)),
                            ),
                            trailing: item.unread
                                ? Container(
                                    width: 9,
                                    height: 9,
                                    decoration: const BoxDecoration(
                                      color: sky,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
