import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-local preview data only. This does not send blocks or bookmarks
/// to a server, and is not an authorization or moderation boundary.
class SavedPreviewPost {
  const SavedPreviewPost({
    required this.id,
    required this.author,
    required this.text,
  });

  final String id;
  final String author;
  final String text;

  Map<String, String> toJson() => {
    'id': id,
    'author': author,
    'text': text,
  };

  static SavedPreviewPost? fromJson(Object? value) {
    if (value is! Map ||
        value['id'] is! String ||
        value['author'] is! String ||
        value['text'] is! String) {
      return null;
    }
    return SavedPreviewPost(
      id: value['id'] as String,
      author: value['author'] as String,
      text: value['text'] as String,
    );
  }
}

class PreviewSocialStore extends ChangeNotifier {
  PreviewSocialStore._();
  static final instance = PreviewSocialStore._();

  final Set<String> _blocked = {};
  final Set<String> _talent = {};
  final Map<String, SavedPreviewPost> _posts = {};
  String _key = 'preview_social_v1:guest';
  Future<void> _pending = Future<void>.value();

  List<String> get blockedUsers => List.unmodifiable(_blocked);
  List<String> get savedTalent =>
      List.unmodifiable(_talent.where((name) => !isBlocked(name)));
  List<SavedPreviewPost> get savedPosts => List.unmodifiable(
    _posts.values.where((post) => !isBlocked(post.author)),
  );

  bool isBlocked(String name) => _blocked.contains(name);
  bool isTalentSaved(String name) => _talent.contains(name);
  bool isPostSaved(String id) => _posts.containsKey(id);

  Future<void> initialize(String accountEmail) async {
    await _pending;
    final key = 'preview_social_v1:${Uri.encodeComponent(accountEmail.trim().toLowerCase())}';
    final prefs = await SharedPreferences.getInstance();
    _key = key;
    _blocked.clear();
    _talent.clear();
    _posts.clear();
    try {
      final decoded = jsonDecode(prefs.getString(key) ?? '{}');
      if (decoded is Map) {
        final blocked = decoded['blocked'];
        final talent = decoded['talent'];
        final posts = decoded['posts'];
        if (blocked is List) _blocked.addAll(blocked.whereType<String>().where((name) => name.isNotEmpty));
        if (talent is List) _talent.addAll(talent.whereType<String>().where((name) => name.isNotEmpty));
        if (posts is List) {
          for (final value in posts) {
            final post = SavedPreviewPost.fromJson(value);
            if (post != null) _posts[post.id] = post;
          }
        }
      }
    } catch (_) {
      // Corrupt preview preferences must not prevent startup.
    }
    notifyListeners();
  }

  Future<void> toggleTalent(String name) async {
    if (name.isEmpty || isBlocked(name)) return;
    if (!_talent.remove(name)) _talent.add(name);
    await _changed();
  }

  Future<void> removeTalent(String name) async {
    if (_talent.remove(name)) await _changed();
  }

  Future<void> togglePost(SavedPreviewPost post) async {
    if (isBlocked(post.author)) return;
    if (_posts.remove(post.id) == null) _posts[post.id] = post;
    await _changed();
  }

  Future<void> removePost(String id) async {
    if (_posts.remove(id) != null) await _changed();
  }

  Future<void> block(String name) async {
    if (name.isNotEmpty && _blocked.add(name)) await _changed();
  }

  Future<void> unblock(String name) async {
    if (_blocked.remove(name)) await _changed();
  }

  Future<void> _changed() {
    notifyListeners();
    final key = _key;
    final snapshot = jsonEncode({
      'blocked': _blocked.toList(),
      'talent': _talent.toList(),
      'posts': _posts.values.map((post) => post.toJson()).toList(),
    });
    _pending = _pending.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(key, snapshot);
      } catch (_) {
        // Keep the local UI usable if the browser disallows persistence.
      }
    });
    return _pending;
  }
}
