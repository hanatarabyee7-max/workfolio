import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account_store.dart';

class ProfileContentEntry {
  const ProfileContentEntry({
    required this.id,
    required this.kind,
    required this.text,
    this.title = '',
    this.author = '',
    this.sourceId = '',
    this.pinned = false,
    this.imageBytes,
    this.fileName,
    this.fileBytes,
  });

  final String id;
  final String kind;
  final String text;
  final String title;
  final String author;
  final String sourceId;
  final bool pinned;
  final Uint8List? imageBytes;
  final String? fileName;
  final Uint8List? fileBytes;

  ProfileContentEntry copyWith({bool? pinned}) => ProfileContentEntry(
    id: id,
    kind: kind,
    text: text,
    title: title,
    author: author,
    sourceId: sourceId,
    pinned: pinned ?? this.pinned,
    imageBytes: imageBytes,
    fileName: fileName,
    fileBytes: fileBytes,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind,
    'text': text,
    'title': title,
    'author': author,
    'sourceId': sourceId,
    'pinned': pinned,
    if (imageBytes != null) 'image': base64Encode(imageBytes!),
    if (fileName != null) 'fileName': fileName,
    if (fileBytes != null) 'file': base64Encode(fileBytes!),
  };

  factory ProfileContentEntry.fromJson(Map<String, dynamic> json) =>
      ProfileContentEntry(
        id: json['id'] as String,
        kind: json['kind'] as String,
        text: json['text'] as String? ?? '',
        title: json['title'] as String? ?? '',
        author: json['author'] as String? ?? '',
        sourceId: json['sourceId'] as String? ?? '',
        pinned: json['pinned'] as bool? ?? false,
        fileName: json['fileName'] as String?,
        fileBytes: json['file'] is String
            ? base64Decode(json['file'] as String)
            : null,
        imageBytes: json['image'] is String
            ? base64Decode(json['image'] as String)
            : null,
      );
}

class ProfileContentStore extends ChangeNotifier {
  ProfileContentStore._();
  static final instance = ProfileContentStore._();
  static const _storageKey = 'profile_content_v1';

  List<ProfileContentEntry> entries = const [];

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_storageKey) ?? const [];
    entries = stored
        .map(
          (value) => ProfileContentEntry.fromJson(
            jsonDecode(value) as Map<String, dynamic>,
          ),
        )
        .toList();
    notifyListeners();
  }

  List<ProfileContentEntry> get pinnedEntries =>
      entries.where((entry) => entry.pinned).toList();

  List<ProfileContentEntry> get portfolioEntries =>
      entries.where((entry) => entry.kind == 'portfolio').toList();

  List<ProfileContentEntry> get activityEntries => entries
      .where((entry) => entry.kind == 'post' || entry.kind == 'repost')
      .toList();

  bool hasRepost(String sourceId) => entries.any(
    (entry) => entry.kind == 'repost' && entry.sourceId == sourceId,
  );

  Future<bool> addPost(String text) async {
    if (!AccountStore.instance.canPublishSocialPosts || text.trim().isEmpty) {
      return false;
    }
    final prefs = await SharedPreferences.getInstance();
    await _add(
      ProfileContentEntry(
        id: 'post-${DateTime.now().microsecondsSinceEpoch}',
        kind: 'post',
        text: text,
        author: prefs.getString('profile_name') ?? 'Hanna N.',
      ),
    );
    return true;
  }

  Future<void> deletePost(String id) => _replace(
    entries.where((entry) => entry.id != id || entry.kind != 'post').toList(),
  );

  Future<void> setRepost({
    required String sourceId,
    required String author,
    required String text,
    required bool reposted,
  }) async {
    if (reposted && !AccountStore.instance.canPublishSocialPosts) return;
    final next = entries
        .where(
          (entry) => !(entry.kind == 'repost' && entry.sourceId == sourceId),
        )
        .toList();
    if (reposted) {
      next.insert(
        0,
        ProfileContentEntry(
          id: 'repost-$sourceId',
          kind: 'repost',
          sourceId: sourceId,
          author: author,
          text: text,
        ),
      );
    }
    await _replace(next);
  }

  Future<void> addPortfolio({
    required String title,
    required String description,
    Uint8List? imageBytes,
    String? fileName,
    Uint8List? fileBytes,
  }) async {
    await _add(
      ProfileContentEntry(
        id: 'portfolio-${DateTime.now().microsecondsSinceEpoch}',
        kind: 'portfolio',
        title: title,
        text: description,
        imageBytes: imageBytes,
        fileName: fileName,
        fileBytes: fileBytes,
      ),
    );
  }

  /// Replaces just the existing attachment, retaining identity and metadata.
  /// The old entry is kept if validation or persistence fails.
  Future<void> replacePortfolio(
    String id, {
    Uint8List? imageBytes,
    String? fileName,
    Uint8List? fileBytes,
  }) async {
    final current = entries.firstWhere(
      (entry) => entry.id == id && entry.kind == 'portfolio',
    );
    final bytes = imageBytes ?? fileBytes;
    if (bytes == null || bytes.isEmpty || bytes.length > 2 * 1024 * 1024 ||
        (imageBytes != null && fileBytes != null)) {
      throw StateError('Choose a non-empty attachment under 2 MB');
    }
    if (current.fileName != null && (fileBytes == null || fileName == null || fileName.trim().isEmpty)) {
      throw StateError('Choose a replacement file');
    }
    if (current.fileName == null && imageBytes == null) {
      throw StateError('Choose a replacement photo');
    }
    final replacement = ProfileContentEntry(
      id: current.id,
      kind: current.kind,
      text: current.text,
      title: current.title,
      author: current.author,
      sourceId: current.sourceId,
      pinned: current.pinned,
      imageBytes: imageBytes,
      fileName: fileName,
      fileBytes: fileBytes,
    );
    await _replace([
      for (final entry in entries)
        if (entry.id == id) replacement else entry,
    ]);
  }

  Future<void> removePortfolio(String id) => _replace(
    entries.where((entry) => entry.kind != 'portfolio' || entry.id != id).toList(),
  );

  Future<void> togglePin(String id) async {
    await _replace([
      for (final entry in entries)
        if (entry.id == id) entry.copyWith(pinned: !entry.pinned) else entry,
    ]);
  }

  Future<void> _add(ProfileContentEntry entry) => _replace([entry, ...entries]);

  Future<void> _replace(List<ProfileContentEntry> next) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final saved = await prefs.setStringList(
        _storageKey,
        next.map((entry) => jsonEncode(entry.toJson())).toList(),
      );
      if (!saved) throw StateError('Could not save profile content');
    } catch (_) {
      // Restore the actual persistence cache if browser storage rejected the
      // write (for instance because the local quota is full).
      try { await prefs.reload(); } catch (_) {}
      rethrow;
    }
    entries = List.unmodifiable(next);
    notifyListeners();
  }
}
