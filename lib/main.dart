import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

import 'data/activity_store.dart';
import 'data/post_comment_store.dart';
import 'data/account_store.dart';
import 'data/profile_content_store.dart';
import 'data/opportunity_store.dart';
import 'widgets/common.dart';
import 'widgets/navigation.dart';
import 'screens/feed_screen.dart';
import 'screens/jobs_screen.dart';
import 'screens/search_screen.dart';
import 'screens/project_workspace_screen.dart';
import 'screens/hiring_screen.dart';
import 'screens/talent_profile_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/consultations_screen.dart';
import 'screens/login_screen.dart';
import 'screens/company_access_screen.dart';
import 'screens/company_business_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  await ActivityStore.instance.initialize();
  await PostCommentStore.instance.initialize();
  await AccountStore.instance.initialize();
  await ProfileContentStore.instance.initialize();
  await OpportunityStore.instance.initialize();

  runApp(
    WorkfolioApp(
      initialTextScale: prefs.getDouble('app_text_scale') ?? 1.0,
      initialLanguage: prefs.getString('app_language') ?? 'English',
      initialDarkMode: prefs.getBool('app_dark_mode') ?? false,
    ),
  );
}

class WorkfolioApp extends StatefulWidget {
  const WorkfolioApp({
    super.key,
    required this.initialTextScale,
    required this.initialLanguage,
    this.initialDarkMode = false,
  });

  final double initialTextScale;
  final String initialLanguage;
  final bool initialDarkMode;

  @override
  State<WorkfolioApp> createState() => _WorkfolioAppState();
}

class _WorkfolioAppState extends State<WorkfolioApp> {
  late double _textScale = widget.initialTextScale;
  late String _language = widget.initialLanguage;
  late bool _darkMode = widget.initialDarkMode;

  void _setDarkMode(bool darkMode) {
    setState(() => _darkMode = darkMode);
    SharedPreferences.getInstance().then(
      (p) => p.setBool('app_dark_mode', darkMode),
    );
  }

  void _setTextScale(double scale) {
    setState(() => _textScale = scale);

    SharedPreferences.getInstance().then(
      (p) => p.setDouble('app_text_scale', scale),
    );
  }

  void _setLanguage(String language) {
    setState(() => _language = language);

    SharedPreferences.getInstance().then(
      (p) => p.setString('app_language', language),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workfolio',
      debugShowCheckedModeBanner: false,
      themeAnimationDuration: Duration.zero,
      locale: Locale(_language == 'العربية' ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        dialogTheme: DialogThemeData(
          alignment: Alignment.center,
          backgroundColor: const Color(0xeaf7fbff),
          surfaceTintColor: Colors.transparent,
          elevation: 16,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: BorderSide(color: Colors.white.withValues(alpha: .94)),
          ),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Color(0xeaf7fbff),
          modalBackgroundColor: Color(0xeaf7fbff),
          surfaceTintColor: Colors.transparent,
          elevation: 16,
          modalElevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          primary: navy,
          secondary: orange,
          surface: const Color(0xfff5f9fd),
          onSurface: ink,
          onPrimary: Colors.white,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
        textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Roboto',
          bodyColor: ink,
          displayColor: navy,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        dialogTheme: DialogThemeData(
          alignment: Alignment.center,
          backgroundColor: const Color(0xe61b2a3e),
          surfaceTintColor: Colors.transparent,
          elevation: 16,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: BorderSide(color: Colors.white.withValues(alpha: .24)),
          ),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Color(0xe61b2a3e),
          modalBackgroundColor: Color(0xe61b2a3e),
          surfaceTintColor: Colors.transparent,
          elevation: 16,
          modalElevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          primary: canvas,
          secondary: orange,
          surface: const Color(0xff182536),
          brightness: Brightness.dark,
        ).copyWith(onSurface: canvas, onPrimary: const Color(0xff101722)),
        iconTheme: const IconThemeData(color: sky),
        listTileTheme: const ListTileThemeData(
          iconColor: sky,
          textColor: canvas,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: navy,
            foregroundColor: canvas,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: navy,
            foregroundColor: canvas,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(foregroundColor: canvas),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: sky),
        ),
        fontFamily: 'Roboto',
        textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Roboto',
          bodyColor: canvas,
          displayColor: canvas,
        ),
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(_textScale)),
        child: child ?? const SizedBox.shrink(),
      ),
      home: WorkfolioHome(
        textScale: _textScale,
        language: _language,
        onLanguageChanged: _setLanguage,
        onTextScaleChanged: _setTextScale,
        darkMode: _darkMode,
        onDarkModeChanged: _setDarkMode,
      ),
    );
  }
}

class WorkfolioHome extends StatefulWidget {
  const WorkfolioHome({
    super.key,
    required this.textScale,
    required this.language,
    required this.onLanguageChanged,
    required this.onTextScaleChanged,
    required this.darkMode,
    required this.onDarkModeChanged,
  });

  final double textScale;
  final String language;
  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<double> onTextScaleChanged;
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<WorkfolioHome> createState() => WorkfolioHomeState();
}

class WorkfolioHomeState extends State<WorkfolioHome> {
  bool authenticated = false;
  Section current = Section.feed;
  String? selectedTalent;
  bool _searchProjects = false;

  final searchController = TextEditingController();

  void navigate(Section section) {
    setState(() {
      current = section;
      if (section == Section.jobs) _searchProjects = false;
      selectedTalent = null;
    });
  }

  void _onAuthenticated() {
    setState(() {
      authenticated = true;
      if (AccountStore.instance.accountType == 'Company') {
        current = Section.business;
      }
    });
    if (AccountStore.instance.accountType == 'Company') return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !AccountStore.instance.isVerified) {
        _showVerificationPending();
      }
    });
  }

  Future<void> _showVerificationPending() async {
    final account = AccountStore.instance;
    final goToProfile = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refreshDialog) {
          final foreground = Theme.of(context).colorScheme.onSurface;
          final isPerson =
              account.accountType == 'Hirer' ||
              account.accountType == 'Freelancer';
          Future<void> capture({required bool selfie}) async {
            try {
              final photo = await ImagePicker().pickImage(
                source: ImageSource.camera,
                imageQuality: 80,
                maxWidth: 1400,
              );
              if (photo == null) return;
              final bytes = await photo.readAsBytes();
              if (selfie) {
                await account.saveSelfiePhoto(bytes);
              } else {
                await account.saveIdentityPhoto(bytes);
              }
              refreshDialog(() {});
            } catch (_) {
              if (dialogContext.mounted) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: AppText(
                      'Allow camera access to take the verification photo.',
                    ),
                  ),
                );
              }
            }
          }

          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620, maxHeight: 680),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: Theme.of(context).brightness == Brightness.dark
                        ? const [
                            Color(0xff29394d),
                            Color(0xff202b3a),
                            Color(0xff182536),
                          ]
                        : const [
                            Color(0xfffcfdff),
                            Color(0xffeaf3fc),
                            Color(0xfff7fbff),
                          ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .96),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xff0f357d).withValues(alpha: .16),
                      blurRadius: 14,
                      offset: const Offset(0, 9),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.verified_user_outlined,
                              color: sky,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppText(
                                'Identity verification',
                                style: TextStyle(
                                  color: foreground,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: displayFont,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppText(
                          isPerson
                              ? 'Take a photo of your ID and a selfie. You can skip this for now; your profile will stay Pending and posting remains locked until approval.'
                              : 'Upload the legal company documents from your profile. The annual subscription remains locked until documents are approved.',
                          style: const TextStyle(fontSize: 16, height: 1.5),
                        ),
                        if (isPerson) ...[
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => capture(selfie: false),
                                icon: Icon(
                                  account.identityPhotoBytes == null
                                      ? Icons.badge_outlined
                                      : Icons.check_circle_outline,
                                ),
                                label: AppText(
                                  account.identityPhotoBytes == null
                                      ? 'Take ID photo'
                                      : 'ID photo captured · retake',
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => capture(selfie: true),
                                icon: Icon(
                                  account.selfiePhotoBytes == null
                                      ? Icons.face_outlined
                                      : Icons.check_circle_outline,
                                ),
                                label: AppText(
                                  account.selfiePhotoBytes == null
                                      ? 'Take selfie'
                                      : 'Selfie captured · retake',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const AppText(
                            'Photos are previewed in this session only. Secure upload and admin review are not connected; use sample images only.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                        const SizedBox(height: 22),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (isPerson)
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, false),
                                  child: const AppText('Skip for now'),
                                ),
                              if (!isPerson)
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, true),
                                  child: const AppText('View profile'),
                                ),
                              FilledButton(
                                onPressed:
                                    isPerson &&
                                        (account.identityPhotoBytes == null ||
                                            account.selfiePhotoBytes == null)
                                    ? null
                                    : () async {
                                        if (isPerson) {
                                          await account.submitVerification();
                                        }
                                        if (dialogContext.mounted) {
                                          Navigator.pop(dialogContext, false);
                                        }
                                      },
                                child: AppText(
                                  isPerson ? 'Submit for review' : 'Continue',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    if (goToProfile == true && mounted) navigate(Section.profile);
  }

  void searchForSkill(String skill) {
    setState(() {
      current = Section.jobs;
      selectedTalent = null;
      searchController.text = skill;
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!authenticated) {
      return LoginScreen(
        isDark: widget.darkMode,
        onAuthenticated: _onAuthenticated,
      );
    }
    return ListenableBuilder(
      listenable: AccountStore.instance,
      builder: (context, _) {
        if (!AccountStore.instance.canEnterAccount) {
          return CompanyAccessScreen(
            onLogout: () => setState(() {
              authenticated = false;
              current = Section.feed;
              selectedTalent = null;
            }),
          );
        }
        return _authenticatedBody(context);
      },
    );
  }

  Widget _authenticatedBody(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 850;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(child: AmbientBackground(isDark: widget.darkMode)),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                TopBar(
                  compact: compact,
                  current: current,
                  onSelect: navigate,
                  search: searchController,
                ),
                Expanded(
                  child: ClipRect(
                    child: AnimatedSwitcher(
                      duration: Duration(
                        milliseconds: isPhone(context) ? 140 : 260,
                      ),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: isPhone(context)
                          ? (child, previous) =>
                                child ?? const SizedBox.shrink()
                          : AnimatedSwitcher.defaultLayoutBuilder,
                      transitionBuilder: (child, animation) {
                        if (isPhone(context)) {
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, .012),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          );
                        }
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, .012),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(
                          '${current.name}:${selectedTalent ?? ''}',
                        ),
                        child: _body(width),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(double width) {
    if (selectedTalent != null) {
      return TalentProfile(
        name: selectedTalent!,
        onMessage: () => navigate(Section.messages),
        onBack: () => setState(() => selectedTalent = null),
      );
    }

    switch (current) {
      case Section.feed:
        return FeedPage(
          foldableOpen: FoldableLayout.isOpen(context),
          onHire: (name) {
            setState(() => selectedTalent = name);
          },
          onJobs: () => navigate(Section.jobs),
          onSkillTap: searchForSkill,
        );

      case Section.profile:
        return const ProfilePage();

      case Section.jobs:
        return JobsPage(
          search: searchController.text,
          initialProjects: _searchProjects,
        );

      case Section.search:
        return SearchPage(
          query: searchController.text,
          onProfile: (name) => setState(() => selectedTalent = name),
          onJobs: (query, projects) {
            setState(() {
              searchController.text = query;
              current = Section.jobs;
              selectedTalent = null;
              _searchProjects = projects;
            });
          },
        );

      case Section.hiring:
        return HiringPage(
          onWorkspace: () => navigate(Section.workspace),
          onChoose: (name) {
            setState(() => selectedTalent = name);
          },
        );

      case Section.workspace:
        return const ProjectWorkspacePage();

      case Section.business:
        return CompanyBusinessDashboard(
          onTalent: (name) => setState(() => selectedTalent = name),
          onWorkspace: () => navigate(Section.workspace),
        );

      case Section.messages:
        return MessagesPage(onWorkspace: () => navigate(Section.workspace));

      case Section.notifications:
        return const NotificationsPage();

      case Section.settings:
        return SettingsPage(
          textScale: widget.textScale,
          language: widget.language,
          onLanguageChanged: widget.onLanguageChanged,
          onTextScaleChanged: widget.onTextScaleChanged,
          darkMode: widget.darkMode,
          onDarkModeChanged: widget.onDarkModeChanged,
        );

      case Section.consultations:
        return const ConsultationsPage();
    }
  }
}
