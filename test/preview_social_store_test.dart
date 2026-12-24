import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/preview_social_store.dart';

void main() {
  test('save, block, unblock, remove and reload local preview data', () async {
    SharedPreferences.setMockInitialValues({});
    final store = PreviewSocialStore.instance;
    await store.initialize('one@example.com');
    const post = SavedPreviewPost(id: 'post1', author: 'Sara', text: 'A project');
    await store.toggleTalent('Sara');
    await store.togglePost(post);
    expect(store.savedTalent, ['Sara']);
    expect(store.savedPosts.single.id, post.id);
    await store.block('Sara');
    expect(store.blockedUsers, ['Sara']);
    expect(store.savedTalent, isEmpty);
    expect(store.savedPosts, isEmpty);
    await store.initialize('one@example.com');
    expect(store.isBlocked('Sara'), isTrue);
    await store.unblock('Sara');
    expect(store.savedTalent, ['Sara']);
    expect(store.savedPosts.single.text, post.text);
    await store.initialize('two@example.com');
    expect(store.blockedUsers, isEmpty);
    expect(store.savedTalent, isEmpty);
    expect(store.savedPosts, isEmpty);
    await store.initialize('one@example.com');
    await store.removeTalent('Sara');
    await store.removePost(post.id);
    await store.initialize('one@example.com');
    expect(store.savedTalent, isEmpty);
    expect(store.savedPosts, isEmpty);
  });
}
