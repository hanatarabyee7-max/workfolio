import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ActivityNotification {
  const ActivityNotification({
    required this.id,
    required this.actor,
    required this.message,
    required this.kind,
    required this.createdAt,
    this.unread = true,
  });

  final String id;
  final String actor;
  final String message;
  final String kind;
  final DateTime createdAt;
  final bool unread;

  ActivityNotification copyWith({bool? unread}) => ActivityNotification(
    id: id,
    actor: actor,
    message: message,
    kind: kind,
    createdAt: createdAt,
    unread: unread ?? this.unread,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'actor': actor,
    'message': message,
    'kind': kind,
    'createdAt': createdAt.toIso8601String(),
    'unread': unread,
  };

  factory ActivityNotification.fromJson(Map<String, dynamic> json) =>
      ActivityNotification(
        id: json['id'] as String,
        actor: json['actor'] as String,
        message: json['message'] as String,
        kind: json['kind'] as String,
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        unread: json['unread'] as bool? ?? true,
      );
}

class ActivityStore {
  ActivityStore._();

  static final instance = ActivityStore._();
  static const _notificationsKey = 'activity_notifications_v1';
  static const _followsKey = 'followed_profiles';

  final ValueNotifier<List<ActivityNotification>> notifications = ValueNotifier(
    const [],
  );
  Set<String> _followedProfiles = {};
  final ValueNotifier<Set<String>> followedProfiles = ValueNotifier(const {});

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _followedProfiles = (prefs.getStringList(_followsKey) ?? []).toSet();
    followedProfiles.value = Set.unmodifiable(_followedProfiles);
    final stored = prefs.getStringList(_notificationsKey);
    if (stored != null) {
      notifications.value =
          stored
              .map(
                (entry) => ActivityNotification.fromJson(
                  jsonDecode(entry) as Map<String, dynamic>,
                ),
              )
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return;
    }

    final now = DateTime.now();
    notifications.value = [
      ActivityNotification(
        id: 'demo-mariam-like',
        actor: 'Mariam Hassan',
        message: 'liked your recent portfolio post.',
        kind: 'like',
        createdAt: now.subtract(const Duration(minutes: 2)),
      ),
      ActivityNotification(
        id: 'demo-omar-repost',
        actor: 'Omar Samir',
        message: 'reposted your project.',
        kind: 'repost',
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      ActivityNotification(
        id: 'demo-layla-follow',
        actor: 'Layla Nabil',
        message: 'started following you.',
        kind: 'follow',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
    await _persist();
  }

  bool isFollowing(String profileName) =>
      _followedProfiles.contains(profileName);

  Future<void> setFollowing(String profileName, bool following) async {
    final prefs = await SharedPreferences.getInstance();
    if (following) {
      _followedProfiles.add(profileName);
      add(
        id: 'follow-$profileName',
        actor: 'Hanna N.',
        message: 'started following $profileName.',
        kind: 'follow',
      );
    } else {
      _followedProfiles.remove(profileName);
      remove('follow-$profileName');
    }
    followedProfiles.value = Set.unmodifiable(_followedProfiles);
    await prefs.setStringList(_followsKey, _followedProfiles.toList());
  }

  bool contains(String id) => notifications.value.any((item) => item.id == id);

  void add({
    required String id,
    required String actor,
    required String message,
    required String kind,
  }) {
    final next = [
      ActivityNotification(
        id: id,
        actor: actor,
        message: message,
        kind: kind,
        createdAt: DateTime.now(),
      ),
      ...notifications.value.where((item) => item.id != id),
    ];
    notifications.value = next;
    _persist();
  }

  void remove(String id) {
    notifications.value = notifications.value
        .where((item) => item.id != id)
        .toList();
    _persist();
  }

  Future<void> markAllRead() async {
    notifications.value = notifications.value
        .map((item) => item.copyWith(unread: false))
        .toList();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _notificationsKey,
      notifications.value.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }
}
