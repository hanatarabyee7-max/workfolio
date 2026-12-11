import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfolio/data/activity_store.dart';
import 'package:workfolio/data/post_comment_store.dart';
import 'package:workfolio/widgets/post_comments.dart';
import 'package:workfolio/widgets/navigation.dart';
import 'package:workfolio/widgets/common.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'profile_name': 'Example User'});
    await ActivityStore.instance.initialize();
    await PostCommentStore.instance.initialize();
  });

  test('threaded replies retain their parent, can nest, persist, and accept reactions', () async {
    final store = PostCommentStore.instance;
    expect(
      await store.addComment(
        postId: 'sara-post',
        postAuthor: 'Sara Mohamed',
        text: 'First reply',
        parentCommentId: 'sara-comment-1',
      ),
      isTrue,
    );
    final firstReply = store.commentsFor('sara-post').last;
    expect(firstReply.author, 'Example User');
    expect(
      await store.addComment(
        postId: 'sara-post',
        postAuthor: 'Sara Mohamed',
        text: 'Nested reply',
        parentCommentId: firstReply.id,
      ),
      isTrue,
    );
    final nested = store.commentsFor('sara-post').last;
    expect(
      await store.addComment(
        postId: 'ahmed-post',
        postAuthor: 'Ahmed',
        text: 'Wrong post',
        parentCommentId: firstReply.id,
      ),
      isFalse,
    );
    await store.setReaction(
      postId: 'sara-post',
      postAuthor: 'Sara Mohamed',
      commentId: nested.id,
      reaction: 'Like',
    );
    await store.initialize();
    final thread = store.threadFor('sara-post');
    expect(thread.map((item) => item.$1.text), [
      'Love the warm color palette!',
      'First reply',
      'Nested reply',
      'Such a beautiful direction.',
    ]);
    expect(thread.map((item) => item.$2), [0, 1, 2, 0]);
    expect(thread[2].$1.parentCommentId, firstReply.id);
    expect(thread[2].$1.myReaction, 'Like');
    expect(
      ActivityStore.instance.notifications.value.any(
        (item) => item.kind == 'comment_reply',
      ),
      isTrue,
    );
  });

  testWidgets(
    'Reply opens targeted composer, posts nested response and updates comment count',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: PostCommentsButton(
                postId: 'sara-post',
                postAuthor: 'Sara Mohamed',
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('2 comments'));
      await tester.pumpAndSettle();
      expect(find.text('Reply'), findsNWidgets(2));
      await tester.tap(find.text('Reply').first);
      await tester.pumpAndSettle();
      expect(find.text('Replying to Mariam Hassan'), findsOneWidget);
      expect(find.text('Write a reply...'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Thanks, great feedback!');
      await tester.tap(find.byTooltip('Send reply'));
      await tester.pumpAndSettle();
      expect(find.text('Thanks, great feedback!'), findsOneWidget);
      expect(find.text('Write a comment...'), findsOneWidget);
      final thread = PostCommentStore.instance.threadFor('sara-post');
      expect(thread[1].$1.parentCommentId, 'sara-comment-1');
      expect(thread[1].$2, 1);
      await tester.tap(find.byTooltip('Close comments'));
      await tester.pumpAndSettle();
      expect(find.text('3 comments'), findsOneWidget);
    },
  );

  testWidgets('Payments is removed from the main navigation', (tester) async {
    Section? selected;
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TopBar(
            compact: true,
            current: Section.feed,
            onSelect: (value) => selected = value,
            search: controller,
          ),
        ),
      ),
    );
    expect(find.text('Payments'), findsNothing);
    await tester.tap(find.text('Jobs'));
    await tester.pump();
    expect(selected, Section.jobs);
  });
}
