import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'activity_store.dart';

class PostComment {
  const PostComment({
    required this.id,
    required this.author,
    required this.text,
    this.myReaction,
    this.parentCommentId,
    this.reactions = const {},
  });

  final String id;
  final String author;
  final String text;
  final String? myReaction;
  final String? parentCommentId;
  final Map<String, int> reactions;

  PostComment copyWith({String? myReaction, Map<String, int>? reactions}) =>
      PostComment(
        id: id,
        author: author,
        text: text,
        myReaction: myReaction,
        parentCommentId: parentCommentId,
        reactions: reactions ?? this.reactions,
      );

  Map<String, Object?> toJson() => {
    'id': id,
    'author': author,
    'text': text,
    'myReaction': myReaction,
    if (parentCommentId != null) 'parentCommentId': parentCommentId,
    'reactions': reactions,
  };

  factory PostComment.fromJson(Map<String, dynamic> json) => PostComment(
    id: json['id'] as String,
    author: json['author'] as String,
    text: json['text'] as String,
    myReaction: json['myReaction'] as String?,
    parentCommentId: json['parentCommentId'] as String?,
    reactions: (json['reactions'] as Map<String, dynamic>? ?? {}).map(
      (key, value) => MapEntry(key, value as int),
    ),
  );
}

class PostCommentStore extends ChangeNotifier {
  PostCommentStore._();

  static final instance = PostCommentStore._();
  static const _storageKey = 'post_comments_v1';

  final Map<String, List<PostComment>> _comments = {};

  List<PostComment> commentsFor(String postId) =>
      List.unmodifiable(_comments[postId] ?? const <PostComment>[]);

  /// Roots and replies in thread order, with depth for display indentation.
  List<(PostComment, int)> threadFor(String postId) {
    final comments = commentsFor(postId);
    final ids = comments.map((comment) => comment.id).toSet();
    final children = <String?, List<PostComment>>{};
    for (final comment in comments) {
      final parent = ids.contains(comment.parentCommentId)
          ? comment.parentCommentId
          : null;
      (children[parent] ??= []).add(comment);
    }
    final visited = <String>{};
    final result = <(PostComment, int)>[];
    void append(PostComment comment, int depth) {
      if (!visited.add(comment.id)) return;
      result.add((comment, depth));
      for (final reply in children[comment.id] ?? const <PostComment>[]) {
        append(reply, depth + 1);
      }
    }

    for (final comment in children[null] ?? const <PostComment>[]) {
      append(comment, 0);
    }
    for (final comment in comments) {
      append(comment, 0);
    }
    return result;
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _comments
        ..clear()
        ..addAll(
          decoded.map(
            (postId, entries) => MapEntry(
              postId,
              (entries as List<dynamic>)
                  .map(
                    (entry) =>
                        PostComment.fromJson(entry as Map<String, dynamic>),
                  )
                  .toList(),
            ),
          ),
        );
      notifyListeners();
      return;
    }

    _comments.clear();
    _comments.addAll({
      'sara-post': [
        const PostComment(
          id: 'sara-comment-1',
          author: 'Mariam Hassan',
          text: 'Love the warm color palette!',
          reactions: {'Love': 2},
        ),
        const PostComment(
          id: 'sara-comment-2',
          author: 'Omar Samir',
          text: 'Such a beautiful direction.',
          reactions: {'Appreciate': 1},
        ),
      ],
      'ahmed-post': [
        const PostComment(
          id: 'ahmed-comment-1',
          author: 'Layla Nabil',
          text: 'This sounds like an exciting opportunity!',
          reactions: {'Like': 1},
        ),
      ],
    });
    await _persist();
    notifyListeners();
  }

  Future<bool> addComment({
    required String postId,
    required String postAuthor,
    required String text,
    String? parentCommentId,
  }) async {
    final value = text.trim();
    if (value.isEmpty) return false;
    PostComment? parent;
    if (parentCommentId != null) {
      for (final comment in commentsFor(postId)) {
        if (comment.id == parentCommentId) {
          parent = comment;
          break;
        }
      }
      if (parent == null) return false;
    }
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('profile_name')?.trim();
    final author = name == null || name.isEmpty ? 'Hanna N.' : name;
    final id = 'comment-${DateTime.now().microsecondsSinceEpoch}';
    final comment = PostComment(
      id: id,
      author: author,
      text: value,
      parentCommentId: parentCommentId,
    );
    final entries = _comments[postId] ??= [];
    entries.add(comment);
    try {
      await _persist();
    } catch (_) {
      entries.removeWhere((item) => item.id == id);
      return false;
    }
    notifyListeners();
    ActivityStore.instance.add(
      id: id,
      actor: author,
      message: parent == null
          ? 'commented on $postAuthor’s post: “${_short(value)}”'
          : 'replied to ${parent.author}’s comment on $postAuthor’s post: “${_short(value)}”',
      kind: parent == null ? 'comment' : 'comment_reply',
    );
    return true;
  }

  Future<void> setReaction({
    required String postId,
    required String postAuthor,
    required String commentId,
    required String reaction,
  }) async {
    final comments = _comments[postId];
    if (comments == null) return;
    final index = comments.indexWhere((comment) => comment.id == commentId);
    if (index < 0) return;

    final previous = comments[index];
    final nextReaction = previous.myReaction == reaction ? null : reaction;
    final counts = Map<String, int>.from(previous.reactions);
    if (previous.myReaction != null) {
      final count = (counts[previous.myReaction!] ?? 1) - 1;
      if (count <= 0) {
        counts.remove(previous.myReaction);
      } else {
        counts[previous.myReaction!] = count;
      }
    }
    if (nextReaction != null) {
      counts[nextReaction] = (counts[nextReaction] ?? 0) + 1;
    }
    comments[index] = previous.copyWith(
      myReaction: nextReaction,
      reactions: counts,
    );
    notifyListeners();
    await _persist();

    final notificationId = 'reaction-$commentId';
    if (nextReaction == null) {
      ActivityStore.instance.remove(notificationId);
    } else {
      ActivityStore.instance.add(
        id: notificationId,
        actor: 'Hanna N.',
        message:
            'reacted with $nextReaction to a comment on $postAuthor’s post.',
        kind: 'comment_reaction',
      );
    }
  }

  String _short(String value) =>
      value.length > 100 ? '${value.substring(0, 97)}…' : value;

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(
      _storageKey,
      jsonEncode(
        _comments.map(
          (key, value) =>
              MapEntry(key, value.map((comment) => comment.toJson()).toList()),
        ),
      ),
    );
    if (!saved) throw StateError('Could not save comments');
  }
}
