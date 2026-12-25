import '../widgets/form_design.dart';
import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';

import '../data/account_store.dart';
import '../data/feature_integrations.dart';
import '../widgets/identity_verification.dart';
import '../widgets/photo_picker.dart';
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
        backgroundColor: WorkfolioFormDesign.panel(dialogContext),
        surfaceTintColor: Colors.transparent,
        title: const AppText('Create a post'),
        content: SizedBox(
          width: 440,
          child: TextField(
            style: WorkfolioFormDesign.value(context),
            controller: _createPostController,
            autofocus: true,
            maxLines: 5,
            maxLength: 500,
            decoration: WorkfolioFormDesign.decoration(
              context,
              const InputDecoration(
                hintText: 'What would you like to share?',
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            style: WorkfolioFormDesign.primaryAction(),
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
            : AccountStore.instance.canPublishSocialPosts ? 'Could not publish. Please retry.' : AccountStore.instance.postRestrictionMessage,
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
    bool pickingAttachment = false;
    String? attachmentError;
    final item = await showHistoryDialog<Map<String, Object?>>(
      historyName: 'portfolio-upload',
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refreshDialog) {
          final dark = Theme.of(context).brightness == Brightness.dark;
          final fieldFill = WorkfolioFormDesign.field(context);
          return AlertDialog(
            backgroundColor: WorkfolioFormDesign.panel(context),
            surfaceTintColor: Colors.transparent,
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
                    WorkfolioFieldLabel(
                      label: 'Project title',
                      child: TextField(
                        style: WorkfolioFormDesign.value(context),
                        controller: _portfolioTitleController,
                        textInputAction: TextInputAction.next,
                        decoration: WorkfolioFormDesign.decoration(context),
                      ),
                    ),
                    const SizedBox(height: 16),
                    WorkfolioFieldLabel(
                      label: 'Description',
                      child: TextField(
                        style: WorkfolioFormDesign.value(context),
                        controller: _portfolioDescriptionController,
                        maxLines: 3,
                        decoration: WorkfolioFormDesign.decoration(context),
                      ),
                    ),
                    const SizedBox(height: 16),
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
                      onSelectionChanged: pickingAttachment ? null : (value) => refreshDialog(() {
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
                    const SizedBox(height: 8),
                    Material(
                      color: fieldFill.withValues(alpha: .65),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: (dark ? sky : navy).withValues(alpha: .30),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        hoverColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        splashColor: Colors.transparent,
                        onTap: pickingAttachment ? null : () async {
                          refreshDialog(() => pickingAttachment = true);
                          try {
                            if (photos) {
                              final data = await pickWorkfolioPhoto(dialogContext, quality: 80);
                              if (data == null) return;
                              if (!dialogContext.mounted) return;
                              refreshDialog(() {
                                if (data.isEmpty || data.length > 2 * 1024 * 1024) {
                                  attachmentError =
                                      'Choose a valid image up to 2 MB.';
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
                          } finally {
                            if (dialogContext.mounted) {
                              refreshDialog(() => pickingAttachment = false);
                            }
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: sky.withValues(alpha: .20),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  photos ? Icons.image_outlined : Icons.upload_file_outlined,
                                  color: dark ? sky : navy,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      photos
                                          ? (imageBytes == null ? 'Choose photo' : 'Change photo')
                                          : (fileName == null ? 'Choose file' : 'Change file'),
                                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 4),
                                    AppText(
                                      photos ? 'Image • Up to 2 MB' : 'File • Up to 2 MB',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                (photos ? imageBytes != null : fileName != null)
                                    ? Icons.edit_outlined : Icons.add_rounded,
                                color: dark ? sky : navy,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (attachmentError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: AppText(
                            attachmentError!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 14,
                            ),
                          ),
                        ),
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
                style: WorkfolioFormDesign.primaryAction(),
                onPressed: pickingAttachment ? null : () {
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

  final Set<String> _updatingMedia = {};
  Future<void> _replacePortfolioFile(ProfileContentEntry entry) async {
    if (!_updatingMedia.add(entry.id)) return;
    try {
      Uint8List? photo;
      Uint8List? data;
      String? name;
      if (entry.fileName == null) {
        photo = await pickWorkfolioPhoto(context);
        if (photo == null) return;
      } else {
        final result = await FilePicker.platform.pickFiles(withData: true,
          type: FileType.any);
        if (result == null) return;
        data = result.files.single.bytes;
        name = result.files.single.name;
      }
      if (!mounted) return;
      await ProfileContentStore.instance.replacePortfolio(entry.id, imageBytes:photo, fileName:name, fileBytes:data);
      if (mounted) _showMessage('Attachment replaced.');
    } catch (_) {
      if (mounted) _showMessage('Replacement failed. Your previous attachment is unchanged. Choose a supported file under 2 MB.');
    } finally { _updatingMedia.remove(entry.id); }
  }

  Future<void> _removePortfolioFile(ProfileContentEntry entry) async {
    final confirmed = await showHistoryDialog<bool>(historyName: 'remove-portfolio-attachment', context:context,builder:(ctx)=>AlertDialog(
      title:const AppText('Remove attachment?'),content:AppText(entry.fileName ?? entry.title),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const AppText('Cancel')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const AppText('Remove'))],
    ));
    if (confirmed != true || !mounted) return;
    try { await ProfileContentStore.instance.removePortfolio(entry.id); }
    catch (_) { if (mounted) _showMessage('Could not remove attachment.'); }
  }

  Future<void> _downloadPortfolioFile(ProfileContentEntry entry) async {
    if (entry.fileName == null) return;
    try {
      if (entry.fileBytes == null) return;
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
              onSelected: (value) async {
                if (value == 'replace') {
                  await _replacePortfolioFile(entry);
                } else if (value == 'remove') {
                  await _removePortfolioFile(entry);
                } else if (value == 'pin') {
                  try { await ProfileContentStore.instance.togglePin(entry.id); }
                  catch (_) { if (mounted) _showMessage('Could not update attachment.'); }
                }
              },
              itemBuilder: (_) => [
                if (entry.kind == 'portfolio') ...[
                  PopupMenuItem(value: 'replace', child: AppText(entry.fileName == null ? 'Replace photo' : 'Replace file')),
                  const PopupMenuItem(value: 'remove', child: AppText('Remove attachment')),
                ],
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
              onSelected: (value) async {
                if (value == 'replace') { await _replacePortfolioFile(entry); }
                else if (value == 'remove') { await _removePortfolioFile(entry); }
                else {
                  try { await ProfileContentStore.instance.togglePin(entry.id); }
                  catch (_) { if (mounted) _showMessage('Could not update attachment.'); }
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'replace', child: AppText(entry.fileName == null ? 'Replace photo' : 'Replace file')),
                const PopupMenuItem(value: 'remove', child: AppText('Remove attachment')),
                PopupMenuItem(value: 'pin', child: AppText(entry.pinned ? 'Unpin' : 'Pin to profile')),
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
                AnimatedBuilder(
                  animation: AccountStore.instance,
                  builder: (context, _) {
                    final account = AccountStore.instance;
                    return Container(
                      height: 140, width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                        gradient: const LinearGradient(colors: [navy, sky]),
                        image: account.coverPhotoBytes != null
                          ? DecorationImage(image: MemoryImage(account.coverPhotoBytes!), fit: BoxFit.cover)
                          : null,
                      ),
                    );
                  },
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
                            image: AccountStore.instance.profilePhotoBytes != null
                                ? MemoryImage(AccountStore.instance.profilePhotoBytes!)
                                : null,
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
                      if (account.verificationReviewNote != null) AppText(account.verificationReviewNote!),
                      if (account.verificationSubmitted)
                        const AppText('Submitted for review · Pending')
                      else if (!account.isVerified)
                        FilledButton.icon(
                          onPressed: () => openIdentityVerification(context),
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: AppText(account.verificationRejected ? 'Resubmit verification' : 'Start identity verification'),
                        ),
                      if (FeatureIntegrations.instance.verificationConnected)
                        TextButton.icon(
                          onPressed: () async {
                            try { await account.refreshIdentityReview(); }
                            catch (_) { if (mounted) _showMessage('Could not refresh verification status.'); }
                          },
                          icon: const Icon(Icons.refresh),
                          label: const AppText('Refresh status'),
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
    try {
      final bytes = await pickWorkfolioPhoto(context, maxWidth: 900);
      if (bytes == null || !mounted) return;
      if (bytes.isEmpty || bytes.length > 2 * 1024 * 1024) throw StateError('Image must be under 2 MB');
      await AccountStore.instance.setProfilePhoto(bytes);
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: AppText('Could not replace photo. Previous image is unchanged.')));
    }
  }

  Future<void> _pickCoverPhoto() async {
    try {
      final bytes = await pickWorkfolioPhoto(context, maxWidth: 1600);
      if (bytes == null || !mounted) return;
      await AccountStore.instance.setCoverPhoto(bytes);
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: AppText('Could not replace cover photo.')));
    }
  }

  Future<void> _removePhoto({required bool cover}) async {
    try {
      if (cover) {
        await AccountStore.instance.setCoverPhoto(null);
      } else {
        await AccountStore.instance.setProfilePhoto(null);
      }
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: AppText(cover ? 'Could not remove cover.' : 'Could not remove photo.'),
        ));
      }
    }
  }

  // Rebuild only the preview labels (and the initials) as the user types.
  // The form, cover image and other screens do not rebuild on each keystroke.
  late final Listenable _previewDetails = Listenable.merge([
    _name, _role, _location,
  ]);

  Widget _photoHeader(BuildContext context, {required bool compact}) {
    final account = AccountStore.instance;
    final cover = account.coverPhotoBytes;
    final photo = account.profilePhotoBytes;
    final dark = WorkfolioFormDesign.dark(context);
    final accent = WorkfolioFormDesign.accent(context);
    final cardColor = dark ? const Color(0xff20344a) : const Color(0xfff3f7fb);
    final avatarSize = compact ? 60.0 : 76.0;
    final coverHeight = compact ? 104.0 : 142.0;
    final actionStyle = TextButton.styleFrom(
      backgroundColor: WorkfolioFormDesign.field(context),
      foregroundColor: accent,
      minimumSize: const Size(0, 42),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
    );

    return Container(
      key: const ValueKey('edit-profile-preview'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: coverHeight + avatarSize / 2,
            child: Stack(
              children: [
                Positioned.fill(
                  bottom: avatarSize / 2,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [navy, Color(0xff255b98), sky],
                      ),
                      image: cover == null ? null : DecorationImage(
                        image: ResizeImage(MemoryImage(cover), width: 1000),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 16,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: cardColor,
                      shape: BoxShape.circle,
                    ),
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _name,
                      builder: (context, value, _) {
                        final trimmed = value.text.trim();
                        return Avatar(
                          initials: trimmed.isEmpty ? 'U' : trimmed[0].toUpperCase(),
                          size: avatarSize,
                          image: photo == null ? null : ResizeImage(
                            MemoryImage(photo), width: 220,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListenableBuilder(
                  listenable: _previewDetails,
                  builder: (context, _) {
                    final name = _name.text.trim();
                    final details = [
                      _role.text.trim(),
                      _location.text.trim(),
                    ].where((value) => value.isNotEmpty).join(' · ');
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty ? appString(context, 'Full name') : name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: accent,
                            fontSize: compact ? 18 : 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (details.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            details,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TextButton.icon(
                      style: actionStyle,
                      onPressed: _pickProfilePhoto,
                      icon: const Icon(Icons.camera_alt_outlined, size: 17),
                      label: AppText(photo == null ? 'Add photo' : 'Change photo'),
                    ),
                    if (photo != null)
                      IconButton(
                        tooltip: appString(context, 'Remove profile photo'),
                        onPressed: () => _removePhoto(cover: false),
                        icon: Icon(Icons.delete_outline, color: accent, size: 19),
                      ),
                    TextButton.icon(
                      style: actionStyle,
                      onPressed: _pickCoverPhoto,
                      icon: const Icon(Icons.image_outlined, size: 17),
                      label: AppText(cover == null ? 'Add cover' : 'Change cover'),
                    ),
                    if (cover != null)
                      IconButton(
                        tooltip: appString(context, 'Remove cover'),
                        onPressed: () => _removePhoto(cover: true),
                        icon: Icon(Icons.delete_outline, color: accent, size: 19),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _personalInformation(BuildContext context) => Column(
    key: const ValueKey('edit-profile-fields'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppText(
        'Personal information',
        style: TextStyle(
          color: WorkfolioFormDesign.accent(context),
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 18),
      _field(_name, 'Full name'),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (context, constraints) {
          // Keep the individual fields readable with large accessibility text.
          final sideBySide = constraints.maxWidth >=
              380 * MediaQuery.textScalerOf(context).scale(1);
          if (sideBySide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _field(_role, 'Job title')),
                const SizedBox(width: 14),
                Expanded(child: _field(_location, 'Location')),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(_role, 'Job title'),
              const SizedBox(height: 16),
              _field(_location, 'Location'),
            ],
          );
        },
      ),
      const SizedBox(height: 16),
      _field(_bio, 'About you', maxLines: 4, required: false,
        hint: 'Tell us about yourself'),
    ],
  );

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    _location.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, {
      'name': _name.text.trim(),
      'role': _role.text.trim(),
      'location': _location.text.trim(),
      'bio': _bio.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = WorkfolioFormDesign.accent(context);
    final separator = WorkfolioFormDesign.line(context).withValues(alpha: .7);
    final compact = MediaQuery.sizeOf(context).width < 720;
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: compact ? 12 : 24, vertical: 16),
      insetAnimationDuration: Duration.zero,
      backgroundColor: WorkfolioFormDesign.panel(context),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 880,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.all(compact ? 18 : 26),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final split = constraints.maxWidth >=
                  640 * MediaQuery.textScalerOf(context).scale(1);
              return Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppText(
                            'Edit profile',
                            style: TextStyle(
                              color: accent,
                              fontSize: compact ? 23 : 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: appString(context, 'Close'),
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close, color: accent),
                        ),
                      ],
                    ),
                    Divider(height: 26, color: separator),
                    if (split)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: constraints.maxWidth * .34,
                            child: _photoHeader(context, compact: false),
                          ),
                          const SizedBox(width: 22),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsetsDirectional.only(start: 22),
                              decoration: BoxDecoration(
                                border: BorderDirectional(
                                  start: BorderSide(color: separator),
                                ),
                              ),
                              child: _personalInformation(context),
                            ),
                          ),
                        ],
                      )
                    else ...[
                      _photoHeader(context, compact: true),
                      const SizedBox(height: 24),
                      _personalInformation(context),
                    ],
                    Divider(height: 32, color: separator),
                    OverflowBar(
                      alignment: MainAxisAlignment.end,
                      spacing: 10,
                      overflowSpacing: 10,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const AppText('Cancel'),
                        ),
                        FilledButton(
                          style: WorkfolioFormDesign.primaryAction(),
                          onPressed: _save,
                          child: const AppText('Save changes'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    bool required = true,
    String? hint,
  }) => WorkfolioFieldLabel(
    label: label,
    child: TextFormField(
      style: WorkfolioFormDesign.value(context),
      key: ValueKey('edit-profile-$label'),
      controller: controller,
      maxLines: maxLines,
      textInputAction: maxLines > 1 ? TextInputAction.newline : TextInputAction.next,
      textAlignVertical: TextAlignVertical.top,
      decoration: WorkfolioFormDesign.decoration(
        context,
        InputDecoration(
          hintText: hint == null ? null : appString(context, hint),
        ),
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
