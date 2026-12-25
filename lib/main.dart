import 'dart:async';

import 'package:flutter/material.dart';
import 'navigation/history_routes.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/browser_bridge.dart';
import 'data/feature_integrations.dart';
import 'widgets/identity_verification.dart';

import 'data/activity_store.dart';
import 'data/post_comment_store.dart';
import 'data/account_store.dart';
import 'data/preview_social_store.dart';
import 'navigation/workfolio_router.dart';
import 'screens/settings/privacy_popups.dart';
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
  await PreviewSocialStore.instance.initialize(AccountStore.instance.accountEmail);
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

  late final WorkfolioRouterDelegate _router = WorkfolioRouterDelegate(
    homeBuilder: (location) => WorkfolioHome(
      textScale: _textScale,
      language: _language,
      onLanguageChanged: _setLanguage,
      onTextScaleChanged: _setTextScale,
      darkMode: _darkMode,
      onDarkModeChanged: _setDarkMode,
      location: location,
      onLocationChanged: _router.open,
      onAuthenticationChanged: _router.authenticationChanged,
    ),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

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
    return MaterialApp.router(
      routerDelegate: _router,
      routeInformationParser: const WorkfolioRouteParser(),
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
        appBarTheme: const AppBarThemeData(
          backgroundColor: Color(0xfff5f9fd),
          foregroundColor: ink,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
        ),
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
        appBarTheme: const AppBarThemeData(
          backgroundColor: Color(0xff182536),
          foregroundColor: canvas,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
        ),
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
    this.location,
    this.onLocationChanged,
    this.onAuthenticationChanged,
  });

  final WorkfolioLocation? location;
  final ValueChanged<WorkfolioLocation>? onLocationChanged;
  final ValueChanged<bool>? onAuthenticationChanged;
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
  bool _promptNotifications = false;
  int _entryAttempt = 0;
  Section current = Section.feed;
  String? selectedTalent;
  bool _searchProjects = false;
  String? _subview;

  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final location = widget.location;
    if (location != null) _applyLocation(location);
  }

  @override
  void didUpdateWidget(covariant WorkfolioHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    final location = widget.location;
    if (location != null && location != oldWidget.location) {
      _applyLocation(location);
    }
  }

  void _applyLocation(WorkfolioLocation location) {
    current = location.section;
    selectedTalent = location.talentId;
    _searchProjects = location.projects;
    _subview = location.subview;
    if (searchController.text != location.query) {
      searchController.text = location.query;
    }
  }

  void _go(WorkfolioLocation location) {
    if (!mounted) return;
    if (location.section == Section.business &&
        !AccountStore.instance.companySubscriptionActive) return;
    setState(() => _applyLocation(location));
    widget.onLocationChanged?.call(location);
  }

  void navigate(Section section) => _go(WorkfolioLocation(
    section: section, query: searchController.text,
  ));

  void _setSubview(String? view) => _go(WorkfolioLocation(
    section: current, query: searchController.text,
    projects: _searchProjects, subview: view,
  ));

  void _openTalent(String name) => _go(WorkfolioLocation(
    section: current, talentId: name, query: searchController.text,
    projects: _searchProjects, subview: _subview,
  ));

  void _closeTalent() => _go(WorkfolioLocation(
    section: current, query: searchController.text, projects: _searchProjects,
    subview: _subview,
    popup: current == Section.settings && widget.onLocationChanged != null
        ? SettingsPrivacyPopup.savedTalent : null,
  ));

  void _openPrivacyPopup(SettingsPrivacyPopup popup) => _go(
    WorkfolioLocation(section: Section.settings, popup: popup),
  );

  Future<void> _logout() async {
    // Preserve the existing local preview authentication. A real logout
    // belongs to the team's authenticated session integration.
    try { await FeatureIntegrations.instance.setPushDeliveryEnabled?.call(false); }
    finally { _signedOut(); }
  }

  void _signedOut() {
    if (!mounted) return;
    _entryAttempt++;
    resetCameraPermission();
    AccountStore.instance.clearVerificationPhotos();
    setState(() {
      _promptNotifications = false;
      authenticated = false;
      _applyLocation(const WorkfolioLocation(login: true));
    });
    final changed = widget.onAuthenticationChanged;
    if (changed != null) Router.neglect(context, () => changed(false));
  }

  Future<void> _onAuthenticated() async {
    await _enterAccount();
  }

  Future<bool> _onRegistrationComplete(BuildContext registrationContext) {
    final route = ModalRoute.of(registrationContext);
    if (route == null || !route.isCurrent) return Future.value(false);
    return _enterAccount(
      registrationRoute: route,
      // Browser Back may cancel the registration while initialization awaits.
      canCommit: () => registrationContext.mounted && route.isCurrent,
    );
  }

  Future<bool> _enterAccount({
    ModalRoute<dynamic>? registrationRoute,
    bool Function()? canCommit,
  }) async {
    final attempt = ++_entryAttempt;
    final account = AccountStore.instance;
    final owner = account.accountEmail;
    bool currentAttempt() => mounted &&
        attempt == _entryAttempt && account.accountEmail == owner;
    bool mayEnter() => currentAttempt() && (canCommit?.call() ?? true);
    if (!mayEnter()) return false;

    await PreviewSocialStore.instance.initialize(owner);
    if (!mayEnter()) return false;
    if (FeatureIntegrations.instance.verificationConnected) {
      try {
        await account.refreshIdentityReview();
      } catch (_) {
        // Fail closed if the server review status cannot be refreshed.
        if (currentAttempt()) account.isVerified = false;
      }
    }
    if (!mayEnter()) return false;

    // Commit the authenticated shell before resetting its signup routes.
    // Both changes happen before the next painted frame, so the route beneath
    // Complete Profile is the authenticated site, not the old login screen.
    setState(() {
      authenticated = true;
      if (account.accountType == 'Company') current = Section.business;
    });
    final changed = widget.onAuthenticationChanged;
    if (changed != null) Router.neglect(context, () => changed(true));

    void afterEntry() {
      if (!currentAttempt() || !authenticated) return;
      if (account.accountType == 'Company') {
        if (account.canEnterAccount) setState(() => _promptNotifications = true);
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!currentAttempt() || !authenticated) return;
        if (!account.isVerified && !account.verificationSubmitted) {
          _showVerificationPending();
        } else {
          setState(() => _promptNotifications = true);
        }
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    }

    // Don't open verification over a closing signup route. Await only the
    // existing transition, without delaying the authenticated shell or
    // blocking the normal Navigator fallback from closing the form.
    if (registrationRoute != null) {
      unawaited(registrationRoute.completed.then<void>((_) => afterEntry()));
    } else {
      afterEntry();
    }
    return true;
  }

  Future<void> _showVerificationPending() async {
    final attempt = _entryAttempt;
    await openIdentityVerification(context);
    if (mounted && authenticated && attempt == _entryAttempt) {
      setState(() => _promptNotifications = true);
    }
  }

  void searchForSkill(String skill) => _go(WorkfolioLocation(
    section: Section.jobs, query: skill,
  ));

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
        onRegistrationComplete: _onRegistrationComplete,
        initialCreatingAccount: _subview == 'signup',
        onModeChanged: (signup) => _go(WorkfolioLocation(
          login: true, subview: signup ? 'signup' : null,
        )),
      );
    }
    return ListenableBuilder(
      listenable: AccountStore.instance,
      builder: (context, _) {
        if (!AccountStore.instance.canEnterAccount) {
          return CompanyAccessScreen(
            onLogout: _logout,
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
                  promptNotifications: _promptNotifications,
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
        onBack: _closeTalent,
      );
    }

    switch (current) {
      case Section.feed:
        return FeedPage(
          foldableOpen: FoldableLayout.isOpen(context),
          onHire: _openTalent,
          onJobs: () => navigate(Section.jobs),
          onSkillTap: searchForSkill,
          initialFollowing: _subview == 'following',
          onFollowingChanged: (following) => _setSubview(following ? 'following' : null),
        );

      case Section.profile:
        return ProfilePage(
          initialPhotos: _subview != 'files',
          onMediaChanged: (photos) => _setSubview(photos ? null : 'files'),
        );

      case Section.jobs:
        return JobsPage(
          search: searchController.text,
          initialProjects: _searchProjects,
          onProjectsChanged: (projects, query) => _go(
            WorkfolioLocation(section: Section.jobs, projects: projects, query: query),
          ),
        );

      case Section.search:
        return SearchPage(
          query: searchController.text,
          onProfile: _openTalent,
          initialCategory: _subview,
          onCategoryChanged: _setSubview,
          onJobs: (query, projects) => _go(WorkfolioLocation(
            section: Section.jobs, query: query, projects: projects,
          )),
        );

      case Section.hiring:
        return HiringPage(
          onWorkspace: () => navigate(Section.workspace),
          onChoose: _openTalent,
        );

      case Section.workspace:
        return ProjectWorkspacePage(
          initialView: _subview,
          onViewChanged: _setSubview,
        );

      case Section.business:
        return CompanyBusinessDashboard(
          onTalent: _openTalent,
          onWorkspace: () => navigate(Section.workspace),
        );

      case Section.messages:
        return MessagesPage(
          onWorkspace: () => navigate(Section.workspace),
          initialThread: (_subview?.startsWith('thread-') ?? false)
              ? int.tryParse(_subview!.substring(7)) : null,
          onThreadChanged: (index) => _setSubview(index == null ? null : 'thread-$index'),
        );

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
          onPrivacyPopup: widget.onLocationChanged == null ? null : _openPrivacyPopup,
        );

      case Section.consultations:
        return ConsultationsPage(initialView: _subview, onViewChanged: _setSubview);
    }
  }
}
