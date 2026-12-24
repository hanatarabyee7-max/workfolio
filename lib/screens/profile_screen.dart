import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

import '../data/account_store.dart';
import '../data/verification_document_picker.dart';
import '../data/profile_content_store.dart';
import '../widgets/common.dart';
import '../widgets/post_comments.dart';
import '../data/payment_data.dart';
import 'payments_screen.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.initialPhotos = true, this.onMediaChanged});
  final bool initialPhotos;
  final ValueChanged<bool>? onMediaChanged;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  final _createPostController = TextEditingController();
  final _portfolioTitleController = TextEditingController();
  final _portfolioDescriptionController = TextEditingController();

  String name = 'Hanna N.';
  String role = 'Product designer';
  Map<String, String> professionalDetails = {};
  List<String> savedSkills = const [];
  late bool _mediaPhotos = widget.initialPhotos;

  @override
  void didUpdateWidget(covariant ProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPhotos != oldWidget.initialPhotos) {
      _mediaPhotos = widget.initialPhotos;
    }
  }

  void _selectMedia(bool photos) {
    setState(() => _mediaPhotos = photos);
    widget.onMediaChanged?.call(photos);
  }
  bool _showSamplePortfolio = true;
  String location = 'Cairo, Egypt';
  String bio =
      'I create clear, human-centered digital experiences. Currently exploring product design, visual storytelling, and the little details that make a product feel right.';

  final List<Map<String, String>> projects = [
    {
      'title': 'Everyday banking',
      'category': 'Finance app',
      'description':
          'A simple banking experience designed to make everyday money management easier.',
      'tools': 'Figma · UI Design · Prototyping',
    },
    {
      'title': 'A little more local',
      'category': 'Community platform',
      'description':
          'A concept that helps people discover local places, shops, and experiences.',
      'tools': 'Figma · UX Research · Visual Design',
    },
    {
      'title': 'Calm health',
      'category': 'Healthcare app',
      'description':
          'A calm and accessible health experience focused on daily wellbeing.',
      'tools': 'Figma · Design Systems · UI Design',
    },
  ];

  final List<Color> projectColors = [
    const Color(0xffaad0d4),
    const Color(0xffe5ad87),
    const Color(0xffbcc9e9),
  ];

  @override
  void initState() {
    super.initState();
    _prefs.then(_loadProfile);
  }

  @override
  void dispose() {
    _createPostController.dispose();
    _portfolioTitleController.dispose();
    _portfolioDescriptionController.dispose();
    super.dispose();
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'HN';

    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  Future<void> _loadProfile(SharedPreferences prefs) async {
    if (!mounted) return;

    setState(() {
      name = prefs.getString('profile_name') ?? name;
      role = prefs.getString('profile_role') ?? role;
      location = prefs.getString('profile_location') ?? location;
      bio = prefs.getString('profile_bio') ?? bio;
      _showSamplePortfolio = !prefs.containsKey('profile_email');
      savedSkills =
          prefs.getStringList('profile_skills_list') ??
          (prefs.getString('profile_skills') ?? '')
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
      professionalDetails = {
        for (final key in ['skills', 'experience', 'education', 'links'])
          key: prefs.getString('profile_$key') ?? '',
      };
    });
  }

  Future<void> _captureVerificationPhoto({required bool selfie}) async {
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1400,
      );
      if (photo == null) return;
      final bytes = await photo.readAsBytes();
      if (selfie) {
        await AccountStore.instance.saveSelfiePhoto(bytes);
      } else {
        await AccountStore.instance.saveIdentityPhoto(bytes);
      }
      if (mounted) {
        _showMessage(
          'Photo preview saved for this session. Secure upload is not connected.',
        );
      }
    } catch (_) {
      if (mounted) {
        _showMessage('Allow camera access to take the verification photo.');
      }
    }
  }

  Future<void> _submitVerification() async {
    await AccountStore.instance.submitVerification();
    if (mounted) {
      _showMessage(
        'Local verification request prepared. Secure review is not connected.',
      );
    }
  }

  Future<void> _createProfilePost() async {
    if (!AccountStore.instance.canPublishSocialPosts) {
      _showMessage(AccountStore.instance.postRestrictionMessage);
      return;
    }
    _createPostController.clear();
    final text = await showHistoryDialog<String>(
      historyName: 'create-profile-post',
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AppText('Create a post'),
        content: SizedBox(
          width: 440,
          child: TextField(
            controller: _createPostController,
            autofocus: true,
            maxLines: 5,
            maxLength: 500,
            decoration: const InputDecoration(
              hintText: 'What would you like to share?',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = _createPostController.text.trim();
              if (value.isNotEmpty) Navigator.pop(dialogContext, value);
            },
            child: const AppText('Post'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    _createPostController.clear();
    if (text == null || text.trim().isEmpty) return;
    final published = await ProfileContentStore.instance.addPost(text.trim());
    if (mounted) {
      _showMessage(
        published
            ? 'Your post was published!'
            : AccountStore.instance.postRestrictionMessage,
      );
    }
  }

  Future<void> _uploadPortfolioItem() async {
    _portfolioTitleController.clear();
    _portfolioDescriptionController.clear();
    Uint8List? imageBytes;
    Uint8List? fileBytes;
    String? fileName;
    bool photos = true;
    String? attachmentError;
    final item = await showHistoryDialog<Map<String, Object?>>(
      historyName: 'portfolio-upload',
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refreshDialog) {
          final dark = Theme.of(context).brightness == Brightness.dark;
          final fieldFill = dark
              ? const Color(0xff243b57)
              : const Color(0xffedf5fb);
          return AlertDialog(
            title: const AppText(
              'Upload portfolio work',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                fontFamily: displayFont,
              ),
            ),
            content: SizedBox(
              width: 460,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _portfolioTitleController,
                      decoration: InputDecoration(
                        labelText: 'Project title',
                        filled: true,
                        fillColor: fieldFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _portfolioDescriptionController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        filled: true,
                        fillColor: fieldFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          label: AppText('Photos'),
                          icon: Icon(Icons.image_outlined),
                        ),
                        ButtonSegment(
                          value: false,
                          label: AppText('Files'),
                          icon: Icon(Icons.attach_file),
                        ),
                      ],
                      selected: {photos},
                      onSelectionChanged: (value) => refreshDialog(() {
                        photos = value.first;
                        imageBytes = null;
                        fileBytes = null;
                        fileName = null;
                        attachmentError = null;
                      }),
                    ),
                    const SizedBox(height: 12),
                    if (imageBytes != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          imageBytes!,
                          height: 130,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    if (fileName != null)
                      ListTile(
                        leading: const Icon(Icons.insert_drive_file_outlined),
                        title: Text(
                          fileName!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${((fileBytes?.length ?? 0) / 1024).toStringAsFixed(0)} KB',
                        ),
                      ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            if (photos) {
                              final image = await ImagePicker().pickImage(
                                source: ImageSource.gallery,
                                imageQuality: 80,
                                maxWidth: 1400,
                              );
                              if (image == null) return;
                              final data = await image.readAsBytes();
                              if (!dialogContext.mounted) return;
                              refreshDialog(() {
                                if (data.length > 2 * 1024 * 1024) {
                                  attachmentError =
                                      'Photo exceeds the 2 MB local storage limit.';
                                  return;
                                }
                                imageBytes = data;
                                attachmentError = null;
                              });
                            } else {
                              final result = await FilePicker.platform
                                  .pickFiles(
                                    withData: true,
                                    type: FileType.any,
                                  );
                              if (result == null || !dialogContext.mounted) {
                                return;
                              }
                              final file = result.files.single;
                              refreshDialog(() {
                                if (file.size > 2 * 1024 * 1024 ||
                                    file.bytes == null ||
                                    file.bytes!.isEmpty) {
                                  attachmentError =
                                      'Choose a non-empty file under 2 MB.';
                                  return;
                                }
                                fileBytes = file.bytes;
                                fileName = file.name;
                                attachmentError = null;
                              });
                            }
                          } catch (_) {
                            if (dialogContext.mounted) {
                              refreshDialog(
                                () => attachmentError =
                                    'Could not open the media picker. Try again.',
                              );
                            }
                          }
                        },
                        icon: Icon(
                          photos ? Icons.image_outlined : Icons.upload_file,
                        ),
                        label: AppText(
                          photos
                              ? (imageBytes == null
                                    ? 'Choose photo'
                                    : 'Change photo')
                              : (fileName == null
                                    ? 'Choose file'
                                    : 'Change file'),
                        ),
                      ),
                    ),
                    const AppText(
                      'Photos or files • Up to 2 MB per attachment for local storage.',
                    ),
                    if (attachmentError != null)
                      Text(
                        attachmentError!,
                        style: const TextStyle(color: Colors.red),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const AppText('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (_portfolioTitleController.text.trim().isEmpty ||
                      (photos ? imageBytes == null : fileBytes == null)) {
                    refreshDialog(
                      () => attachmentError =
                          'Enter a project title and select an attachment.',
                    );
                    return;
                  }
                  {
                    Navigator.pop(dialogContext, {
                      'title': _portfolioTitleController.text.trim(),
                      'description': _portfolioDescriptionController.text
                          .trim(),
                      'image': imageBytes,
                      'fileName': fileName,
                      'fileBytes': fileBytes,
                    });
                  }
                },
                child: const AppText('Add to portfolio'),
              ),
            ],
          );
        },
      ),
    );
    if (!mounted) return;
    _portfolioTitleController.clear();
    _portfolioDescriptionController.clear();
    if (item == null) return;
    try {
      await ProfileContentStore.instance.addPortfolio(
        title: item['title']! as String,
        description: item['description']! as String,
        imageBytes: item['image'] as Uint8List?,
        fileName: item['fileName'] as String?,
        fileBytes: item['fileBytes'] as Uint8List?,
      );
      if (mounted) {
        _selectMedia(item['fileBytes'] == null);
        _showMessage('Portfolio work added.');
      }
    } catch (_) {
      if (mounted) {
        _showMessage(
          'Could not save this attachment. Local storage may be full.',
        );
      }
    }
  }

  Future<void> _downloadPortfolioFile(ProfileContentEntry entry) async {
    if (entry.fileBytes == null || entry.fileName == null) return;
    try {
      await FilePicker.platform.saveFile(
        fileName: entry.fileName,
        bytes: entry.fileBytes,
      );
    } catch (_) {
      if (mounted) _showMessage('Could not save the file.');
    }
  }

  Widget _profileActivityCard(ProfileContentEntry entry) => CardBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              entry.kind == 'repost'
                  ? Icons.repeat_rounded
                  : entry.kind == 'portfolio'
                  ? Icons.work_outline_rounded
                  : Icons.person_outline_rounded,
              color: sky,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppText(
                entry.kind == 'repost'
                    ? 'Reposted ${entry.author}’s post'
                    : entry.kind == 'portfolio'
                    ? entry.title
                    : 'Your post',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'pin') {
                  ProfileContentStore.instance.togglePin(entry.id);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'pin',
                  child: AppText(entry.pinned ? 'Unpin' : 'Pin to profile'),
                ),
              ],
            ),
          ],
        ),
        if (entry.imageBytes != null) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Image.memory(
              entry.imageBytes!,
              width: double.infinity,
              height: 180,
              fit: BoxFit.cover,
            ),
          ),
        ],
        if (entry.fileName != null)
          TextButton.icon(
            onPressed: () => _downloadPortfolioFile(entry),
            icon: const Icon(Icons.download_outlined),
            label: Text(entry.fileName!, overflow: TextOverflow.ellipsis),
          ),
        if (entry.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          AppText(entry.text),
        ],
        if (entry.kind == 'post' ||
            (entry.kind == 'repost' && entry.sourceId.isNotEmpty)) ...[
          const SizedBox(height: 10),
          PostCommentsButton(
            postId: entry.kind == 'repost' ? entry.sourceId : entry.id,
            postAuthor: entry.author.isEmpty ? name : entry.author,
          ),
        ],
      ],
    ),
  );

  Widget _portfolioEntryTile(ProfileContentEntry entry) => CardBox(
    padding: const EdgeInsets.all(10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: entry.imageBytes == null
              ? Container(
                  height: 125,
                  color: const Color(0xffdcebf5),
                  child: Center(
                    child: Icon(
                      entry.fileName == null
                          ? Icons.work_outline_rounded
                          : Icons.insert_drive_file_outlined,
                      color: navy,
                      size: 35,
                    ),
                  ),
                )
              : Image.memory(
                  entry.imageBytes!,
                  height: 125,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: AppText(
                entry.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              onSelected: (_) =>
                  ProfileContentStore.instance.togglePin(entry.id),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'pin',
                  child: AppText(entry.pinned ? 'Unpin' : 'Pin to profile'),
                ),
              ],
            ),
          ],
        ),
        if (entry.fileName != null) ...[
          Text(entry.fileName!, maxLines: 1, overflow: TextOverflow.ellipsis),
          TextButton.icon(
            onPressed: () => _downloadPortfolioFile(entry),
            icon: const Icon(Icons.download_outlined),
            label: const AppText('Download file'),
          ),
        ],
      ],
    ),
  );

  Future<void> _editProfile() async {
    final result = await showHistoryDialog<Map<String, String>>(
      historyName: 'edit-profile',
      context: context,
      builder: (_) => _EditProfileDialog(
        name: name,
        role: role,
        location: location,
        bio: bio,
      ),
    );

    if (result == null || !mounted) return;
    final prefs = await _prefs;
    await prefs.setString('profile_name', result['name']!);
    await prefs.setString('profile_role', result['role']!);
    await prefs.setString('profile_location', result['location']!);
    await prefs.setString('profile_bio', result['bio']!);

    if (!mounted) return;
    setState(() {
      name = result['name']!;
      role = result['role']!;
      location = result['location']!;
      bio = result['bio']!;
    });
    _showMessage('Profile updated successfully.');
  }

  Future<void> _shareProfile() async {
    final profileText =
        '''
$name
$role${location.isEmpty ? '' : ' · $location'}

$bio

Portfolio:
${projects.map((p) => '• ${p['title']}').join('\n')}

Shared from Workfolio.
''';

    await Clipboard.setData(ClipboardData(text: profileText));

    if (!mounted) return;
    _showMessage('Profile details copied to clipboard.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: AppText(
            message,
            style: const TextStyle(color: Colors.white),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: navy,
        ),
      );
  }

  void _showProject(int index) {
    final project = projects[index];

    showHistoryDialog(
      historyName: 'portfolio-project',
      replayPayload: index,
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: projectColors[index],
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Icon(
                  Icons.dashboard_customize_outlined,
                  color: (Theme.of(context).brightness == Brightness.dark
                      ? sky
                      : Colors.white),
                  size: 55,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              project['category']!,
              style: TextStyle(
                color: (Theme.of(context).brightness == Brightness.dark
                    ? orange
                    : ink.withValues(alpha: .72)),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              project['title']!,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: (Theme.of(context).brightness == Brightness.dark
                    ? canvas
                    : navy),
                fontFamily: displayFont,
              ),
            ),
            const SizedBox(height: 12),
            Text(project['description']!),
            const SizedBox(height: 12),
            AppText(
              'Tools: ${project['tools']}',
              style: TextStyle(
                fontSize: 12,
                color: (Theme.of(context).brightness == Brightness.dark
                    ? canvas
                    : ink),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AppText('Close'),
          ),
        ],
      ),
    );
  }

  void _showSkill(String skill) {
    showHistoryDialog(
      historyName: 'skill-details',
      replayPayload: skill,
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: AppText(skill),
        content: AppText(
          'This skill is part of $name\'s professional profile.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AppText('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    registerHistoryReplayer(context, 'create-profile-post', (_) => _createProfilePost());
    registerHistoryReplayer(context, 'portfolio-upload', (_) => _uploadPortfolioItem());
    registerHistoryReplayer(context, 'edit-profile', (_) => _editProfile());
    registerHistoryReplayer(context, 'portfolio-project', (payload) => _showProject(payload as int));
    registerHistoryReplayer(context, 'skill-details', (payload) => _showSkill(payload as String));
    return FutureBuilder<SharedPreferences>(
      future: _prefs,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(
            child: AppText('Could not load profile. Please try again.'),
          );
        }

        return _buildProfile(
          showAvailability:
              snapshot.data!.getBool('settings_show_availability') ?? true,
        );
      },
    );
  }

  Widget _buildProfile({required bool showAvailability}) {
    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardBox(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 140,
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(18),
                    ),
                    gradient: LinearGradient(colors: [navy, sky]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedBuilder(
                        animation: AccountStore.instance,
                        builder: (context, _) => Transform.translate(
                          offset: const Offset(0, -30),
                          child: Avatar(
                            initials: initials,
                            size: 78,
                            color: const Color(0xffdcebf5),
                            image:
                                AccountStore.instance.profilePhotoBytes == null
                                ? null
                                : MemoryImage(
                                    AccountStore.instance.profilePhotoBytes!,
                                  ),
                          ),
                        ),
                      ),
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          fontFamily: displayFont,
                          fontFamilyFallback: const ['Roboto', 'Arial'],
                          color:
                              (Theme.of(context).brightness == Brightness.dark
                              ? canvas
                              : navy),
                        ),
                      ),
                      AppText(
                        '$role${location.isEmpty ? '' : ' · $location'}',
                        style: TextStyle(
                          color:
                              (Theme.of(context).brightness == Brightness.dark
                              ? canvas
                              : ink),
                        ),
                      ),
                      if (showAvailability) ...[
                        const SizedBox(height: 10),
                        const Chip(
                          avatar: Icon(
                            Icons.circle,
                            color: Color(0xff16803d),
                            size: 10,
                          ),
                          label: AppText('Available for work'),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        bio,
                        style: TextStyle(
                          height: 1.5,
                          color:
                              (Theme.of(context).brightness == Brightness.dark
                              ? canvas
                              : ink),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: savedSkills.map((skill) {
                          return InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => _showSkill(skill),
                            child: Tag(skill),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _editProfile,
                            icon: const Icon(Icons.edit_outlined),
                            label: const AppText('Edit profile'),
                          ),
                          TextButton.icon(
                            onPressed: _shareProfile,
                            icon: const Icon(Icons.share_outlined),
                            label: const AppText('Share'),
                          ),
                          ListenableBuilder(
                            listenable: AccountStore.instance,
                            builder: (context, _) {
                              final canPost =
                                  AccountStore.instance.canPublishSocialPosts;
                              return FilledButton.tonalIcon(
                                onPressed: _createProfilePost,
                                icon: Icon(
                                  canPost
                                      ? Icons.add_comment_outlined
                                      : Icons.lock_outline,
                                ),
                                label: const AppText('Create post'),
                              );
                            },
                          ),
                          OutlinedButton.icon(
                            onPressed: () => pushHistoryRoute<void>(
                              context,
                              name: 'payments',
                              standalone: true,
                              createRoute: (_) => MaterialPageRoute<void>(
                                builder: (_) => const PaymentCenterScreen(),
                              ),
                            ),
                            icon: const Icon(Icons.payments_outlined),
                            label: const AppText('Payments'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _uploadPortfolioItem,
                            icon: const Icon(
                              Icons.add_photo_alternate_outlined,
                            ),
                            label: const AppText('Upload portfolio media'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AnimatedBuilder(
            animation: AccountStore.instance,
            builder: (context, _) {
              final account = AccountStore.instance;
              return CardBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_user_outlined, color: sky),
                        const SizedBox(width: 9),
                        Expanded(
                          child: AppText(
                            account.isVerified
                                ? 'Identity verified'
                                : 'Account verification',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Chip(label: AppText(account.verificationStatus)),
                      ],
                    ),
                    AppText('Account type: ${account.accountType}'),
                    if (account.accountType != 'Company') ...[
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          OutlinedButton.icon(
                            onPressed: account.isVerified
                                ? null
                                : () =>
                                      _captureVerificationPhoto(selfie: false),
                            icon: Icon(
                              account.identityPhotoBytes == null
                                  ? Icons.badge_outlined
                                  : Icons.check_circle_outline,
                            ),
                            label: AppText(
                              account.identityPhotoBytes == null
                                  ? 'Take ID photo'
                                  : 'Retake ID photo',
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: account.isVerified
                                ? null
                                : () => _captureVerificationPhoto(selfie: true),
                            icon: Icon(
                              account.selfiePhotoBytes == null
                                  ? Icons.face_outlined
                                  : Icons.check_circle_outline,
                            ),
                            label: AppText(
                              account.selfiePhotoBytes == null
                                  ? 'Take selfie'
                                  : 'Retake selfie',
                            ),
                          ),
                        ],
                      ),
                      if (account.identityPhotoBytes != null &&
                          account.selfiePhotoBytes != null)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: account.verificationSubmitted
                              ? const AppText('Submitted for review · Pending')
                              : FilledButton.icon(
                                  onPressed: _submitVerification,
                                  icon: const Icon(Icons.send_outlined),
                                  label: const AppText('Submit for review'),
                                ),
                        ),
                    ],
                    if (account.accountType == 'Freelancer' &&
                        account.freelancerCategories.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: AppText(
                          'Categories: ${account.freelancerCategories.join(', ')}',
                        ),
                      ),
                    if (account.accountType == 'Hirer')
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: AppText(
                          'Hiring for: ${account.hirerPreference}',
                        ),
                      ),
                    if (account.accountType == 'Company' &&
                        account.companyName.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(account.companyName),
                      ),
                    if (account.accountType == 'Company') ...[
                      const SizedBox(height: 9),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final files = await pickVerificationDocuments();
                          if (files.isNotEmpty) {
                            await account.saveVerificationFiles(files);
                          }
                        },
                        icon: const Icon(Icons.upload_file),
                        label: const AppText('Select legal documents'),
                      ),
                      const AppText(
                        'Select sample files only. Secure document upload and administrative review are not connected.',
                      ),

                      AppText(
                        '${account.verificationFiles.length} legal files selected.',
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? orange
                              : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const AppText(
                        'Business Suite Pro',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const AppText(
                        'EGP 25,000 / year',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      AppText(
                        'Approximately USD ${(annualSubscriptionMinor / 100 / configuredEgpPerUsd).toStringAsFixed(0)} / year',
                      ),
                      const SizedBox(height: 8),
                      AppText(
                        account.companySubscriptionActive
                            ? 'Active · Business Suite Pro'
                            : account.isVerified
                            ? 'Awaiting payment integration'
                            : 'Locked · legal approval required',
                      ),
                      const AppText(
                        'Exclusive hiring dashboard, unlimited posts and offers, candidate recommendations and full project team matching.',
                      ),
                      const SizedBox(height: 10),
                      const AppText('Subscription start: —'),
                      AppText(
                        account.companySubscriptionExpiresAt == null
                            ? 'Expiration / renewal: —'
                            : 'Expiration / renewal: ${MaterialLocalizations.of(context).formatMediumDate(account.companySubscriptionExpiresAt!)}',
                      ),
                      const AppText(
                        'Payment history and receipts: no records connected',
                      ),
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        onPressed: account.companySubscriptionActive
                            ? null
                            : () =>
                                  openPaymentCheckout(context, companyQuote()),
                        icon: Icon(
                          account.isVerified
                              ? Icons.payments_outlined
                              : Icons.lock_outline,
                        ),
                        label: AppText(
                          account.companySubscriptionActive
                              ? 'Subscription active'
                              : account.isVerified
                              ? 'Pay annual subscription'
                              : 'View subscription plan',
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          if (professionalDetails.values.any((value) => value.isNotEmpty)) ...[
            const SizedBox(height: 18),
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppText(
                    'Professional information',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  for (final entry in professionalDetails.entries.where(
                    (entry) => entry.value.isNotEmpty,
                  )) ...[
                    const SizedBox(height: 12),
                    AppText(
                      entry.key == 'links'
                          ? 'Professional links'
                          : entry.key[0].toUpperCase() + entry.key.substring(1),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    AppText(entry.value),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          AnimatedBuilder(
            animation: ProfileContentStore.instance,
            builder: (context, _) {
              final pinned = ProfileContentStore.instance.pinnedEntries;
              if (pinned.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.push_pin_rounded, color: orange, size: 19),
                          SizedBox(width: 7),
                          AppText(
                            'Pinned',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (final entry in pinned) ...[
                        _profileActivityCard(entry),
                        if (entry != pinned.last) const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'Media / Portfolio',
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
                const SizedBox(height: 13),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const AppText('Photos'),
                      selected: _mediaPhotos,
                      onSelected: (_) => _selectMedia(true),
                    ),
                    ChoiceChip(
                      label: const AppText('Files'),
                      selected: !_mediaPhotos,
                      onSelected: (_) => _selectMedia(false),
                    ),
                    OutlinedButton.icon(
                      onPressed: _uploadPortfolioItem,
                      icon: const Icon(Icons.add),
                      label: const AppText('Upload media'),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                if (_mediaPhotos && _showSamplePortfolio)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isSmall = constraints.maxWidth < 500;

                      return isSmall
                          ? Column(
                              children: List.generate(
                                projects.length,
                                (index) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _portfolioCard(index),
                                ),
                              ),
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: List.generate(
                                projects.length,
                                (index) => Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: index == 2 ? 0 : 10,
                                    ),
                                    child: _portfolioCard(index),
                                  ),
                                ),
                              ),
                            );
                    },
                  ),
                AnimatedBuilder(
                  animation: ProfileContentStore.instance,
                  builder: (context, _) {
                    final added = ProfileContentStore.instance.portfolioEntries
                        .where(
                          (entry) => _mediaPhotos
                              ? entry.fileName == null
                              : entry.fileName != null,
                        )
                        .toList();
                    if (added.isEmpty) {
                      return _showSamplePortfolio && _mediaPhotos
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: AppText(
                                _mediaPhotos
                                    ? 'No photos uploaded yet.'
                                    : 'No files uploaded yet.',
                              ),
                            );
                    }

                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final tileWidth = constraints.maxWidth < 450
                              ? constraints.maxWidth
                              : (constraints.maxWidth - 20) / 3;
                          return Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final entry in added)
                                SizedBox(
                                  width: tileWidth,
                                  child: _portfolioEntryTile(entry),
                                ),
                            ],
                          );
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          AnimatedBuilder(
            animation: ProfileContentStore.instance,
            builder: (context, _) {
              final activity = ProfileContentStore.instance.activityEntries
                  .where((entry) => !entry.pinned)
                  .toList();
              if (activity.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      'Posts and reposts',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: displayFont,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final entry in activity) ...[
                      _profileActivityCard(entry),
                      if (entry != activity.last) const SizedBox(height: 12),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _portfolioCard(int index) {
    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: () => _showProject(index),
      child: PortfolioTile(
        title: projects[index]['title']!,
        color: projectColors[index],
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.name,
    required this.role,
    required this.location,
    required this.bio,
  });

  final String name;
  final String role;
  final String location;
  final String bio;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);
  late final _role = TextEditingController(text: widget.role);
  late final _location = TextEditingController(text: widget.location);
  late final _bio = TextEditingController(text: widget.bio);

  Future<void> _pickProfilePhoto() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 900,
      imageQuality: 82,
    );
    if (image == null) return;
    final bytes = await image.readAsBytes();
    await AccountStore.instance.setProfilePhoto(bytes);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    _location.dispose();
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(
      'Edit profile',
      style: TextStyle(
        fontFamily: displayFont,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).brightness == Brightness.dark ? canvas : navy,
      ),
    ),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Avatar(
                    initials: _name.text.isEmpty
                        ? 'U'
                        : _name.text.trim()[0].toUpperCase(),
                    size: 52,
                    image: AccountStore.instance.profilePhotoBytes == null
                        ? null
                        : MemoryImage(AccountStore.instance.profilePhotoBytes!),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickProfilePhoto,
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: const AppText('Upload profile photo'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              _field(_name, 'Full name'),
              _field(_role, 'Job title'),
              _field(_location, 'Location'),
              _field(_bio, 'About you', maxLines: 4, required: false),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const AppText('Cancel'),
      ),
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: navy,
          foregroundColor: Theme.of(context).brightness == Brightness.dark
              ? canvas
              : Colors.white,
        ),
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(context, {
            'name': _name.text.trim(),
            'role': _role.text.trim(),
            'location': _location.text.trim(),
            'bio': _bio.text.trim(),
          });
        },
        child: const AppText('Save changes'),
      ),
    ],
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    bool required = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: appString(context, label),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return appString(context, 'Please enter $label');
        }
        return null;
      },
    ),
  );
}

class PortfolioTile extends StatelessWidget {
  const PortfolioTile({super.key, required this.title, required this.color});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 125,
          width: double.infinity,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Center(
            child: Icon(
              Icons.dashboard_customize_outlined,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? sky
                  : Colors.white),
              size: 40,
            ),
          ),
        ),
        const SizedBox(height: 7),
        AppText(
          title,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
