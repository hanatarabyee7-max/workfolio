import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/account_store.dart';
import '../data/app_data.dart';
import '../screens/settings/privacy_popups.dart';
import '../widgets/common.dart';
import 'history_routes.dart';

@immutable
class WorkfolioLocation {
  const WorkfolioLocation({
    this.section = Section.feed,
    this.talentId,
    this.query = '',
    this.projects = false,
    this.popup,
    this.login = false,
    this.subview,
    this.layers = const [],
  });

  final Section section;
  final String? talentId;
  final String query;
  final bool projects;
  final SettingsPrivacyPopup? popup;
  final bool login;
  final String? subview;
  final List<String> layers;

  WorkfolioLocation withLayers(List<String> ids) => WorkfolioLocation(
    section: section, talentId: talentId, query: query, projects: projects,
    popup: popup, login: login, subview: subview, layers: List.unmodifiable(ids),
  );

  WorkfolioLocation get base => layers.isEmpty ? this : withLayers(const []);

  @override
  bool operator ==(Object other) =>
      other is WorkfolioLocation &&
      other.section == section &&
      other.talentId == talentId &&
      other.query == query &&
      other.projects == projects &&
      other.popup == popup &&
      other.login == login &&
      other.subview == subview &&
      listEquals(other.layers, layers);

  @override
  int get hashCode => Object.hash(
    section, talentId, query, projects, popup, login, subview, Object.hashAll(layers),
  );
}

class WorkfolioRouteParser extends RouteInformationParser<WorkfolioLocation> {
  const WorkfolioRouteParser();

  @override
  Future<WorkfolioLocation> parseRouteInformation(
    RouteInformation routeInformation,
  ) {
    final allParts = routeInformation.uri.pathSegments
        .where((segment) => segment.isNotEmpty)
        .toList();
    final layerAt = allParts.indexOf('_views');
    final layers = layerAt < 0 ? <String>[] : allParts.sublist(layerAt + 1);
    final path = layerAt < 0 ? allParts : allParts.sublist(0, layerAt);
    final subviewAt = path.indexOf('_tab');
    final subview = subviewAt >= 0 && path.length == subviewAt + 2
        ? path[subviewAt + 1] : null;
    final parts = subviewAt < 0 ? path : path.sublist(0, subviewAt);
    final state = routeInformation.state;
    final query = state is Map && state['query'] is String
        ? state['query'] as String
        : '';
    if (parts.isEmpty) {
      return SynchronousFuture(const WorkfolioLocation());
    }
    if (parts.first == 'login') {
      return SynchronousFuture(WorkfolioLocation(login: true, subview: subview, layers: layers));
    }
    Section? section;
    for (final item in Section.values) {
      if (item.name == parts.first) section = item;
    }
    if (section == null) {
      return SynchronousFuture(const WorkfolioLocation());
    }
    final projects = section == Section.jobs &&
        parts.length >= 2 && parts[1] == 'projects';
    final offset = projects ? 2 : 1;
    final talentId = parts.length == offset + 2 && parts[offset] == 'talent'
        ? parts[offset + 1]
        : null;
    final popup = section == Section.settings && parts.length == 2
        ? SettingsPrivacyPopup.fromSlug(parts[1])
        : null;
    return SynchronousFuture(
      WorkfolioLocation(
        section: section,
        talentId: talentId,
        query: query,
        projects: projects,
        popup: popup,
        subview: subview,
        layers: layers,
      ),
    );
  }

  @override
  RouteInformation restoreRouteInformation(WorkfolioLocation configuration) {
    final segments = <String>[
      '',
      if (configuration.login)
        'login'
      else ...[
        configuration.section.name,
        if (configuration.section == Section.jobs && configuration.projects)
          'projects',
        if (configuration.talentId != null) ...[
          'talent',
          configuration.talentId!,
        ] else if (configuration.popup != null)
          configuration.popup!.slug,
      ],
      if (configuration.subview != null) ...[
        '_tab', configuration.subview!,
      ],
      if (configuration.layers.isNotEmpty) ...['_views', ...configuration.layers],
    ];
    return RouteInformation(
      uri: Uri(pathSegments: segments),
      // Search text is kept in history state, not in the public URL.
      state: <String, Object?>{'query': configuration.query},
    );
  }
}

class WorkfolioRouterDelegate extends RouterDelegate<WorkfolioLocation>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<WorkfolioLocation> {
  WorkfolioRouterDelegate({required this.homeBuilder}) {
    _signedIn = false;
    _location = _safe(
      const WorkfolioLocation(),
    );
    AccountStore.instance.addListener(_accountChanged);
  }

  final Widget Function(WorkfolioLocation location) homeBuilder;

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  late bool _signedIn;
  late WorkfolioLocation _location;
  late final AppHistoryController _history = AppHistoryController(
    navigatorKey, notifyListeners,
    () => (_location, _signedIn, AccountStore.instance.accountEmail, AccountStore.instance.canEnterAccount),
  );
  List<String>? _pendingLayers;
  int _restoreGeneration = 0;
  bool _disposed = false;

  WorkfolioLocation _defaultLocation() {
    return WorkfolioLocation(
      section: AccountStore.instance.companySubscriptionActive
          ? Section.business
          : Section.feed,
    );
  }

  WorkfolioLocation _safe(WorkfolioLocation next) {
    if (!_signedIn) {
      return WorkfolioLocation(login: true, subview: next.login && next.subview == 'signup' ? 'signup' : null);
    }
    final account = AccountStore.instance;
    if (!account.canEnterAccount) return const WorkfolioLocation();
    if (next.login ||
        (next.section == Section.business && !account.companySubscriptionActive)) {
      return _defaultLocation();
    }
    // This preview's profile catalogue uses names, not server IDs.
    if (next.talentId != null && !profilesData.containsKey(next.talentId)) {
      return WorkfolioLocation(
        section: next.section, query: next.query, projects: next.projects, subview: next.subview,
      );
    }
    final view = next.subview;
    if (view != null) {
      final valid = switch (next.section) {
        Section.feed => view == 'following',
        Section.profile => view == 'files',
        Section.search => const ['professionals', 'companies', 'jobs', 'projects', 'posts'].contains(view),
        Section.workspace => const ['official-offers', 'applications', 'payments', 'disputes'].contains(view),
        Section.messages => RegExp(r'^thread-[0-9]+$').hasMatch(view),
        Section.consultations => view == 'team' || RegExp(r'^(team-)?detail-[0-9]+$').hasMatch(view),
        _ => false,
      };
      if (!valid) return WorkfolioLocation(
        section: next.section, talentId: next.talentId, query: next.query,
        projects: next.projects, popup: next.popup,
      );
    }
    return next;
  }

  @override
  WorkfolioLocation get currentConfiguration =>
      _location.withLayers(_pendingLayers ?? _history.activeIds);

  void open(WorkfolioLocation next) {
    final safe = _safe(next.base);
    if (_location == safe) return;
    _restoreGeneration++;
    _pendingLayers = null;
    _history.restore(const []);
    _history.discardSuspendedForms();
    _location = safe;
    notifyListeners();
  }

  void authenticationChanged(bool signedIn) {
    if (_signedIn != signedIn) {
      _restoreGeneration++;
      _pendingLayers = null;
      _history.reset();
    }
    _signedIn = signedIn;
    open(signedIn ? _defaultLocation() : const WorkfolioLocation(login: true));
  }

  void _accountChanged() {
    open(_location);
  }

  @override
  Future<void> setNewRoutePath(WorkfolioLocation configuration) async {
    final requested = configuration.base;
    final next = _safe(requested);
    // Never restore a private view on a different or unauthorized base page.
    final ids = requested == next ? configuration.layers : const <String>[];
    final generation = ++_restoreGeneration;
    _pendingLayers = null;
    if (next == _location) {
      _history.restore(ids);
      notifyListeners();
      return;
    }
    _history.restore(const []);
    _location = next;
    // On a multi-step browser traversal, mount the correct base screen before
    // opening its saved views. Keep the intended URL while it is mounting.
    if (ids.isNotEmpty) {
      _pendingLayers = ids;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_disposed || generation != _restoreGeneration) return;
        _pendingLayers = null;
        _history.restore(ids);
        notifyListeners();
      });
    }
    notifyListeners();
  }

  @override
  Widget build(BuildContext context) {
    final popup = _location.popup;
    return AppHistoryScope(
      controller: _history,
      child: Navigator(
        key: navigatorKey,
        observers: [_history],
        pages: <Page<void>>[
          MaterialPage<void>(
            key: const ValueKey('workfolio-shell'),
            child: homeBuilder(_location),
          ),
          if (popup != null &&
              !_location.login &&
              _location.section == Section.settings &&
              AccountStore.instance.canEnterAccount)
            _PrivacyPopupPage(
              popup: popup,
              onOpenProfile: (id) => open(
                WorkfolioLocation(section: Section.settings, talentId: id),
              ),
            ),
        ],
        onDidRemovePage: (page) {
          // Explicit close (the popup's X) updates the route too. Browser back
          // already changed _location, so removing an old page is a no-op.
          if (page is _PrivacyPopupPage && _location.popup == page.popup) {
            open(const WorkfolioLocation(section: Section.settings));
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _history.disposeHistory();
    AccountStore.instance.removeListener(_accountChanged);
    super.dispose();
  }
}

class _PrivacyPopupPage extends Page<void> {
  _PrivacyPopupPage({
    required this.popup,
    required this.onOpenProfile,
  }) : super(key: ValueKey(popup), name: 'settings/${popup.slug}');

  final SettingsPrivacyPopup popup;
  final ValueChanged<String> onOpenProfile;

  @override
  Route<void> createRoute(BuildContext context) => DialogRoute<void>(
    context: context,
    settings: this,
    barrierDismissible: false,
    builder: (dialogContext) => buildSettingsPrivacyPopup(
      dialogContext,
      popup,
      onOpenProfile: onOpenProfile,
    ),
  );
}
