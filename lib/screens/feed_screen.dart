import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';
import 'package:flutter/services.dart';

import '../data/activity_store.dart';
import '../data/account_store.dart';
import '../data/profile_content_store.dart';
import '../data/preview_social_store.dart';
import '../widgets/post_comments.dart';
import '../widgets/common.dart';
import '../widgets/post_translation.dart';
import '../widgets/follow_button.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({
    super.key,
    required this.onHire,
    required this.onJobs,
    required this.onSkillTap,
    this.foldableOpen = false,
    this.canPost = true,
    this.initialFollowing = false,
    this.onFollowingChanged,
  });

  final ValueChanged<String> onHire;
  final VoidCallback onJobs;
  final ValueChanged<String> onSkillTap;
  final bool foldableOpen;
  final bool canPost;
  final bool initialFollowing;
  final ValueChanged<bool>? onFollowingChanged;

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  late bool followingOnly = widget.initialFollowing;

  @override
  void didUpdateWidget(covariant FeedPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFollowing != oldWidget.initialFollowing) {
      followingOnly = widget.initialFollowing;
    }
  }
  bool get _canPost =>
      widget.canPost && AccountStore.instance.canPublishSocialPosts;
  final _social = PreviewSocialStore.instance;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppText(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: navy,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> createPost() async {
    if (!_canPost) {
      showMessage(AccountStore.instance.postRestrictionMessage);
      return;
    }
    final result = await showHistoryDialog<String>(
      historyName: 'create-feed-post',
      context: context,
      builder: (_) => const _CreatePostDialog(),
    );

    if (result != null && mounted) {
      final published =
          _canPost && await ProfileContentStore.instance.addPost(result);
      if (mounted) {
        showMessage(
          published
              ? 'Your post was published!'
              : AccountStore.instance.postRestrictionMessage,
        );
      }
    }
  }

  void showImageMessage() {
    showMessage(
      _canPost
          ? 'Image upload is not connected yet.'
          : AccountStore.instance.postRestrictionMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    registerHistoryReplayer(context, 'create-feed-post', (_) => createPost());
    return ListenableBuilder(
      listenable: Listenable.merge([
        ActivityStore.instance.followedProfiles,
        AccountStore.instance,
        ProfileContentStore.instance,
        _social,
      ]),
      builder: (context, _) {
        final entries = ProfileContentStore.instance.entries
            .where((entry) => entry.kind == 'post' && !_social.isBlocked(entry.author))
            .toList();
        Widget post(int index) {
          final entry = entries[index];
          return Padding(
            key: ValueKey(entry.id),
            padding: const EdgeInsets.only(bottom: 16),
            child: NewPostCard(
              postId: entry.id,
              postAuthor: entry.author.isEmpty ? 'Hanna N.' : entry.author,
              content: entry.text,
              onDelete: () async {
                await ProfileContentStore.instance.deletePost(entry.id);
                await _social.removePost(entry.id);
                if (mounted) showMessage('Post deleted');
              },
            ),
          );
        }

        final header = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              'Friday, October 23, 2026',
              style: TextStyle(
                color: (Theme.of(context).brightness == Brightness.dark
                    ? orange
                    : Colors.black45),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 7),
            AppText(
              'Good morning, Hanna 👋',
              style: TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.w800,
                fontFamily: displayFont,
                fontFamilyFallback: const ['Roboto', 'Arial'],
                color: (Theme.of(context).brightness == Brightness.dark
                    ? canvas
                    : navy),
              ),
            ),
            const SizedBox(height: 22),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: AppText('Explore')),
                ButtonSegment(value: true, label: AppText('Following')),
              ],
              selected: {followingOnly},
              onSelectionChanged: (values) {
                setState(() => followingOnly = values.first);
                widget.onFollowingChanged?.call(followingOnly);
              },
            ),
            const SizedBox(height: 16),
          ],
        );
        final composer = Column(
          children: [
            Composer(
              canPost: _canPost,
              onCreatePost: createPost,
              onImageTap: showImageMessage,
            ),
            const SizedBox(height: 16),
          ],
        );
        final featured = Column(
          children: [
            if (followingOnly &&
                !ActivityStore.instance.isFollowing('Sara Mohamed') &&
                !ActivityStore.instance.isFollowing('Ahmed Mostafa'))
              const CardBox(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: AppText(
                    'No posts from followed accounts yet. Explore and follow people to see their updates here.',
                  ),
                ),
              ),
            if (!_social.isBlocked('Sara Mohamed') &&
                (!followingOnly || ActivityStore.instance.isFollowing('Sara Mohamed')))
              PostCard(
                onJobs: widget.onJobs,
                saved: _social.isPostSaved('sara-post'),
                onSave: () => _social.togglePost(const SavedPreviewPost(
                  id: 'sara-post',
                  author: 'Sara Mohamed',
                  text: 'A little look at a brand refresh I wrapped up this week ✨ The goal was to make a neighborhood coffee shop feel warm, familiar, and just a bit unexpected.',
                )),
                onMessage: showMessage,
              ),
            const SizedBox(height: 16),
            if (!_social.isBlocked('Ahmed Mostafa') &&
                (!followingOnly || ActivityStore.instance.isFollowing('Ahmed Mostafa')))
              ProjectPost(onHire: widget.onHire, onMessage: showMessage),
          ],
        );
        final sidebar = Column(
          children: [
            if (!followingOnly) WelcomeCard(onJobs: widget.onJobs),
            const SizedBox(height: 16),
            if (!followingOnly) TalentCard(onHire: widget.onHire),
            const SizedBox(height: 16),
            if (!followingOnly) TrendingCard(onSkillTap: widget.onSkillTap),
          ],
        );
        if (isPhone(context)) {
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: pageInsets(context),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(child: header),
                    SliverToBoxAdapter(child: composer),
                    if (!followingOnly)
                      SliverList.builder(
                        itemCount: entries.length,
                        itemBuilder: (_, i) => post(i),
                      ),
                    SliverToBoxAdapter(child: featured),
                    SliverToBoxAdapter(child: sidebar),
                  ],
                ),
              ),
            ],
          );
        }
        return PageFrame(
          child: LayoutBuilder(
            builder: (context, box) {
              final narrow =
                  box.maxWidth < 900 &&
                  !(widget.foldableOpen && box.maxWidth >= 600);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  header,
                  Flex(
                    direction: narrow ? Axis.vertical : Axis.horizontal,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExpandedIf(
                        narrow: narrow,
                        child: Column(
                          children: [
                            composer,
                            if (!followingOnly)
                              ...List.generate(entries.length, post),
                            featured,
                          ],
                        ),
                      ),
                      if (!narrow) const SizedBox(width: 20),
                      SizedBox(
                        width: narrow ? double.infinity : 295,
                        child: sidebar,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _CreatePostDialog extends StatefulWidget {
  const _CreatePostDialog();

  @override
  State<_CreatePostDialog> createState() => _CreatePostDialogState();
}

class _CreatePostDialogState extends State<_CreatePostDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    child: GlassSurface(
      radius: 20,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Create a post',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? canvas
                      : navy,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 180,
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  textAlignVertical: TextAlignVertical.top,
                  expands: true,
                  maxLines: null,
                  minLines: null,
                  maxLength: 500,
                  decoration: InputDecoration(
                    hintText: appString(
                      context,
                      'What would you like to share?',
                    ),
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xff182536).withValues(alpha: .52)
                        : Colors.white.withValues(alpha: .78),
                    contentPadding: const EdgeInsets.all(15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white24
                            : const Color(0xffcbd9e5),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white24
                            : const Color(0xffcbd9e5),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const AppText('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: navy),
                    onPressed: () {
                      final text = _controller.text.trim();
                      if (text.isNotEmpty) Navigator.pop(context, text);
                    },
                    child: const AppText('Post'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// COMPOSER

class Composer extends StatelessWidget {
  const Composer({
    super.key,
    required this.onCreatePost,
    required this.onImageTap,
    this.canPost = true,
  });

  final VoidCallback onCreatePost;
  final VoidCallback onImageTap;
  final bool canPost;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Row(
        children: [
          const Avatar(initials: 'HN', size: 42),
          const SizedBox(width: 13),
          Expanded(
            child: InkWell(
              onTap: onCreatePost,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 43,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xff182536).withValues(alpha: .62)
                      : const Color(0xfff1f6fa),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: AppText(
                  canPost
                      ? 'Share an update or a project...'
                      : 'Verify your identity to post',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? orange
                        : Colors.black45),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: appString(context, 'Add image'),
            onPressed: onImageTap,
            icon: Icon(
              canPost ? Icons.image_outlined : Icons.lock_outline,
              color: sky,
            ),
          ),
        ],
      ),
    );
  }
}

// NEW POST

class NewPostCard extends StatelessWidget {
  const NewPostCard({
    super.key,
    required this.postId,
    required this.postAuthor,
    required this.content,
    required this.onDelete,
  });

  final String postId, postAuthor;
  final String content;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(
                initials: postAuthor
                    .split(' ')
                    .where((part) => part.isNotEmpty)
                    .take(2)
                    .map((part) => part[0])
                    .join()
                    .toUpperCase(),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      postAuthor,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : navy),
                        fontFamily: displayFont,
                      ),
                    ),
                    AppText(
                      'Just now',
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? orange
                            : Colors.black45),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'delete') onDelete();
                  if (value == 'copy') {
                    Clipboard.setData(ClipboardData(text: content));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: AppText('Post copied')),
                    );
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'copy', child: AppText('Copy post')),
                  PopupMenuItem(value: 'delete', child: AppText('Delete post')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          PostTranslation(
            text: content,
            style: TextStyle(
              height: 1.7,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : ink),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(),
          Row(
            children: [
              const Icon(Icons.check_circle_outline, color: sky, size: 18),
              const SizedBox(width: 7),
              Expanded(
                child: AppText(
                  'Published',
                  style: TextStyle(
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? orange
                        : Colors.black54),
                    fontSize: 12,
                  ),
                ),
              ),
              PostCommentsButton(postId: postId, postAuthor: postAuthor),
              ListenableBuilder(
                listenable: PreviewSocialStore.instance,
                builder: (context, _) {
                  final store = PreviewSocialStore.instance;
                  return IconButton(
                    tooltip: appString(context, store.isPostSaved(postId)
                        ? 'Unsave post' : 'Save post'),
                    icon: Icon(store.isPostSaved(postId)
                        ? Icons.bookmark : Icons.bookmark_border),
                    onPressed: () => store.togglePost(SavedPreviewPost(
                      id: postId, author: postAuthor, text: content,
                    )),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// POST CARD

class PostCard extends StatefulWidget {
  const PostCard({
    super.key,
    required this.onJobs,
    required this.saved,
    required this.onSave,
    required this.onMessage,
  });

  final VoidCallback onJobs;
  final bool saved;
  final VoidCallback onSave;
  final ValueChanged<String> onMessage;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool liked = false;
  int likes = 48;
  bool reposted = false;
  int reposts = 6;

  @override
  void initState() {
    super.initState();
    liked = ActivityStore.instance.contains('like-sara-post');
    reposted = ActivityStore.instance.contains('repost-sara-post');
    if (liked) likes++;
    if (reposted) reposts++;
  }

  void toggleLike() {
    setState(() {
      liked = !liked;
      likes += liked ? 1 : -1;
    });
    if (liked) {
      ActivityStore.instance.add(
        id: 'like-sara-post',
        actor: 'Hanna N.',
        message: 'liked Sara Mohamed’s post.',
        kind: 'like',
      );
    } else {
      ActivityStore.instance.remove('like-sara-post');
    }
  }

  void toggleRepost() {
    setState(() {
      reposted = !reposted;
      reposts += reposted ? 1 : -1;
    });
    if (reposted) {
      ActivityStore.instance.add(
        id: 'repost-sara-post',
        actor: 'Hanna N.',
        message: 'reposted Sara Mohamed’s post.',
        kind: 'repost',
      );
    } else {
      ActivityStore.instance.remove('repost-sara-post');
    }
    ProfileContentStore.instance.setRepost(
      sourceId: 'sara-post',
      author: 'Sara Mohamed',
      text:
          'A little look at a brand refresh I wrapped up this week ✨ The goal was to make a neighborhood coffee shop feel warm, familiar, and just a bit unexpected.',
      reposted: reposted,
    );
  }

  void showPostMenu(String value) {
    if (value == 'save') {
      final wasSaved = widget.saved;
      widget.onSave();
      widget.onMessage(wasSaved ? 'Post removed from saved' : 'Post saved');
    } else if (value == 'share') {
      Clipboard.setData(
        const ClipboardData(
          text: 'Check out this brand refresh by Sara Mohamed on Workfolio!',
        ),
      );
      widget.onMessage('Post link copied');
    } else if (value == 'report') {
      widget.onMessage('Report submitted for review');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Avatar(initials: 'SM'),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sara Mohamed',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: displayFont,
                        fontFamilyFallback: const ['Roboto', 'Arial'],
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : navy),
                      ),
                    ),
                    AppText(
                      'Brand designer · 2h ago',
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? orange
                            : Colors.black45),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const FollowButton(profileName: 'Sara Mohamed'),
              PopupMenuButton<String>(
                onSelected: showPostMenu,
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'save',
                    child: AppText(widget.saved ? 'Unsave post' : 'Save post'),
                  ),
                  const PopupMenuItem(
                    value: 'share',
                    child: AppText('Copy post link'),
                  ),
                  const PopupMenuItem(
                    value: 'report',
                    child: AppText('Report post'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          PostTranslation(
            text:
                'A little look at a brand refresh I wrapped up this week ✨ '
                'The goal was to make a neighborhood coffee shop feel warm, '
                'familiar, and just a bit unexpected.',
            style: TextStyle(
              height: 1.5,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : ink),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            height: 185,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                colors: [Color(0xffc8734d), Color(0xffefc18e)],
              ),
            ),
            child: const Stack(
              children: [
                Positioned(
                  left: 22,
                  top: 20,
                  child: AppText(
                    'SLOW\nMORNINGS',
                    style: TextStyle(
                      color: Color(0xfffff3df),
                      fontFamily: 'serif',
                      height: .95,
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Positioned(
                  right: 25,
                  bottom: 20,
                  child: Icon(
                    Icons.coffee_rounded,
                    size: 80,
                    color: Color(0x99fff3df),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          const Divider(),
          Row(
            children: [
              InkWell(
                onTap: toggleLike,
                child: Row(
                  children: [
                    Icon(
                      liked ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color: liked ? Colors.red : orange,
                    ),
                    const SizedBox(width: 6),
                    AppText(
                      '$likes',
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? orange
                            : Colors.black54),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 22),
              InkWell(
                onTap: toggleRepost,
                child: Row(
                  children: [
                    Icon(
                      reposted ? Icons.repeat_rounded : Icons.repeat,
                      size: 20,
                      color: reposted ? sky : Colors.black45,
                    ),
                    const SizedBox(width: 6),
                    AppText(
                      '$reposts',
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? orange
                            : Colors.black54),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 22),
              const PostCommentsButton(
                postId: 'sara-post',
                postAuthor: 'Sara Mohamed',
              ),
              const Spacer(),
              IconButton(
                tooltip: appString(
                  context,
                  widget.saved ? 'Unsave post' : 'Save post',
                ),
                onPressed: widget.onSave,
                icon: Icon(
                  widget.saved ? Icons.bookmark : Icons.bookmark_border,
                  color: widget.saved ? navy : Colors.black45,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// PROJECT POST

class ProjectPost extends StatefulWidget {
  const ProjectPost({super.key, required this.onHire, required this.onMessage});

  final ValueChanged<String> onHire;
  final ValueChanged<String> onMessage;

  @override
  State<ProjectPost> createState() => _ProjectPostState();
}

class _ProjectPostState extends State<ProjectPost> {
  bool interested = false;
  bool liked = false;
  bool reposted = false;

  @override
  void initState() {
    super.initState();
    liked = ActivityStore.instance.contains('like-ahmed-post');
    reposted = ActivityStore.instance.contains('repost-ahmed-post');
  }

  void toggleProjectAction(String action) {
    final isLike = action == 'like';
    final id = isLike ? 'like-ahmed-post' : 'repost-ahmed-post';
    final active = isLike ? !liked : !reposted;
    setState(() {
      if (isLike) {
        liked = active;
      } else {
        reposted = active;
      }
    });
    if (active) {
      ActivityStore.instance.add(
        id: id,
        actor: 'Hanna N.',
        message: '${isLike ? 'liked' : 'reposted'} Ahmed Mostafa’s post.',
        kind: action,
      );
    } else {
      ActivityStore.instance.remove(id);
    }
    if (!isLike) {
      ProfileContentStore.instance.setRepost(
        sourceId: 'ahmed-post',
        author: 'Ahmed Mostafa',
        text:
            'We’re looking for a creative mind to help us shape the visual identity of our new product. Remote and flexible. Know someone great?',
        reposted: active,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Avatar(initials: 'AM', color: Color(0xffffe3d8)),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ahmed Mostafa',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: displayFont,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? canvas
                            : navy),
                      ),
                    ),
                    Text(
                      'Founder at Monochrome · 5h ago',
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? orange
                            : Colors.black45),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const FollowButton(profileName: 'Ahmed Mostafa'),
            ],
          ),
          const SizedBox(height: 14),
          const PostTranslation(
            text:
                'We’re looking for a creative mind to help us shape the visual '
                'identity of our new product. Remote and flexible. '
                'Know someone great?',
            style: TextStyle(height: 1.5),
          ),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [Tag('Brand identity'), Tag('Remote'), Tag('Freelance')],
          ),
          const SizedBox(height: 13),
          const Divider(),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => toggleProjectAction('like'),
                icon: Icon(
                  liked ? Icons.favorite_rounded : Icons.favorite_border,
                  color: liked ? orange : null,
                ),
                label: AppText(liked ? 'Liked' : 'Like'),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => toggleProjectAction('repost'),
                icon: Icon(Icons.repeat_rounded, color: reposted ? sky : null),
                label: AppText(reposted ? 'Reposted' : 'Repost'),
              ),
              const Spacer(),
              ListenableBuilder(
                listenable: PreviewSocialStore.instance,
                builder: (context, _) {
                  final store = PreviewSocialStore.instance;
                  return IconButton(
                    tooltip: appString(context, store.isPostSaved('ahmed-post')
                        ? 'Unsave post' : 'Save post'),
                    icon: Icon(store.isPostSaved('ahmed-post')
                        ? Icons.bookmark : Icons.bookmark_border),
                    onPressed: () => store.togglePost(const SavedPreviewPost(
                      id: 'ahmed-post', author: 'Ahmed Mostafa',
                      text: 'We’re looking for a creative mind to help us shape the visual identity of our new product. Remote and flexible. Know someone great?',
                    )),
                  );
                },
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(left: 12, top: 2, bottom: 8),
            child: PostCommentsButton(
              postId: 'ahmed-post',
              postAuthor: 'Ahmed Mostafa',
            ),
          ),
          Row(
            children: [
              Expanded(
                child: AppText(
                  'Project opportunity',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: displayFont,
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : navy),
                  ),
                ),
              ),
              OutlinedButton(
                onPressed: () => widget.onHire('Mariam Hassan'),
                child: const AppText('Explore talent'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() => interested = !interested);
                widget.onMessage(
                  interested
                      ? 'Interest removed'
                      : 'You expressed interest in this project',
                );
              },
              icon: Icon(
                interested ? Icons.check_circle : Icons.person_add_alt_1,
              ),
              label: AppText(interested ? 'Interested' : 'I’m interested'),
            ),
          ),
        ],
      ),
    );
  }
}

// WELCOME CARD

class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key, required this.onJobs});

  final VoidCallback onJobs;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Your next big thing\nstarts here.',
            style: TextStyle(
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : Colors.white),
              fontWeight: FontWeight.bold,
              fontFamily: displayFont,
              fontSize: 20,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const AppText(
            'Meet your community. Find your next opportunity.',
            style: TextStyle(
              color: Color(0xffcfdaee),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onJobs,
              style: FilledButton.styleFrom(backgroundColor: orange),
              child: const AppText('Explore jobs'),
            ),
          ),
        ],
      ),
    );
  }
}

// TALENT CARD

class TalentCard extends StatelessWidget {
  const TalentCard({super.key, required this.onHire});

  final ValueChanged<String> onHire;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'People to know',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: displayFont,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 14),
          for (final p in const [
            ('MK', 'Mariam Hassan', 'UI/UX Designer'),
            ('YK', 'Youssef Khaled', 'Illustrator'),
            ('LN', 'Layla Nabil', 'Motion Designer'),
          ])
            if (!PreviewSocialStore.instance.isBlocked(p.$2))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => onHire(p.$2),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Avatar(initials: p.$1, size: 38),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              p.$2,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontFamily: displayFont,
                                fontSize: 12,
                              ),
                            ),
                            AppText(
                              p.$3,
                              style: TextStyle(
                                color:
                                    (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? orange
                                    : Colors.black45),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward,
                        size: 17,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? sky
                            : navy),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          TextButton(
            onPressed: PreviewSocialStore.instance.isBlocked('Mariam Hassan')
                ? null
                : () => onHire('Mariam Hassan'),
            child: const AppText('See all talent →'),
          ),
        ],
      ),
    );
  }
}

// TRENDING CARD

class TrendingCard extends StatelessWidget {
  const TrendingCard({super.key, required this.onSkillTap});

  final ValueChanged<String> onSkillTap;

  @override
  Widget build(BuildContext context) {
    final skills = ['UI design', 'Illustration', 'Figma', 'Branding'];

    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Trending skills',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: displayFont,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 7,
            runSpacing: 8,
            children: skills.map((skill) {
              return ActionChip(
                label: AppText(skill),
                onPressed: () => onSkillTap(skill),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
