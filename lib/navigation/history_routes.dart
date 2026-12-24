import 'dart:async';

import 'package:flutter/material.dart';

/// In-memory history for screens, forms and dialogs opened by the app.
/// Only opaque IDs are stored in browser history; no form content, message,
/// document, password or payment information belongs in a URL.
class AppHistoryController extends NavigatorObserver {
  AppHistoryController(this.navigatorKey, this.onChanged, this.currentScope);

  final GlobalKey<NavigatorState> navigatorKey;
  final VoidCallback onChanged;
  final Object Function() currentScope;
  final Map<String, _HistoryEntry<dynamic>> _entries = {};
  final Map<(Object, String), _HistoryReplayer> _replayers = {};
  String? _replayingId;

  void registerReplayer(BuildContext owner, String name, void Function(Object?) open) {
    _replayers[(currentScope(), name)] = _HistoryReplayer(owner, open);
    // Remove callbacks tied to previously disposed widgets.
    _replayers.removeWhere((_, replayer) => !replayer.owner.mounted);
    if (_replayers.length > 192) _replayers.remove(_replayers.keys.first);
  }
  final List<_HistoryEntry<dynamic>> _active = [];
  final Set<Route<dynamic>> _suspended = {};
  final String _session = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  int _sequence = 0;
  bool _restoring = false;
  bool _notificationPending = false;
  bool _disposed = false;

  List<String> get activeIds => List.unmodifiable(_active.map((e) => e.id));

  Future<T?> push<T>(
    BuildContext owner,
    String name,
    Route<T> Function(BuildContext) createRoute, {
    bool standalone = false,
    Object? replayPayload,
  }) {
    final slug = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9-]'), '-');
    final replayingId = _replayingId;
    _replayingId = null;
    final entry = _HistoryEntry<T>(
      replayingId ?? '$slug-$_session-${++_sequence}',
      name,
      owner,
      currentScope(),
      createRoute,
      standalone,
      replayPayload,
    );
    // An explicit new navigation after browser Back creates a new browser
    // branch. Resolve abandoned form futures without submitting their data.
    if (!_restoring) discardSuspendedForms();
    _entries[entry.id]?.cancel();
    _entries[entry.id] = entry;
    _push(entry);
    _prune();
    return entry.result.future;
  }

  void _push<T>(_HistoryEntry<T> entry) {
    final nav = navigatorKey.currentState;
    if (nav == null || _disposed) {
      entry.cancel();
      return;
    }
    final route = entry.createRoute(nav.context);
    entry.route = route;
    entry.suspended = false;
    entry.closed = false;
    _active.add(entry);
    // A new Route instance is required on Forward. In particular, do not
    // repush a Route that Flutter has already disposed.
    nav.push<T>(route).then<void>((value) async {
      if (route is TransitionRoute<T>) await route.completed;
      final suspended = _suspended.remove(route);
      if (suspended) return;
      if (!entry.result.isCompleted) entry.result.complete(value);
    });
    _notify();
  }

  /// Returns the history entries which could actually be restored.
  /// Browser navigation removes routes without delivering a form submission
  /// or confirming a destructive action. The original result future is
  /// kept pending while the user can move Forward to that form.
  List<String> restore(List<String> ids) {
    _restoring = true;
    try {
      var common = 0;
      while (common < ids.length &&
          common < _active.length &&
          _active[common].id == ids[common]) {
        common++;
      }
      final nav = navigatorKey.currentState;
      while (_active.length > common) {
        final entry = _active.last;
        final route = entry.route;
        if (nav == null || route == null || !route.isActive) {
          _active.removeLast();
          continue;
        }
        // Dismiss transient Flutter menus above this tracked surface.
        nav.popUntil((r) => identical(r, route) || r.settings is Page);
        if (!route.isCurrent) {
          _active.remove(entry);
          entry.cancel();
          continue;
        }
        _suspended.add(route);
        entry.suspended = true;
        _active.removeLast();
        nav.pop();
      }

      for (var i = common; i < ids.length; i++) {
        final entry = _entries[ids[i]];
        if (entry == null || entry.scope != currentScope()) break;
        if (entry.canRestore) {
          _push(entry);
        } else {
          // The original page might have been disposed after a multi-step
          // traversal. Re-bind a registered open-only action to its NEW owner.
          if (!entry.suspended || entry.closed) break;
          final replayer = _replayers[(entry.scope, entry.name)];
          if (replayer == null || !replayer.owner.mounted) break;
          _replayingId = entry.id;
          try {
            replayer.open(entry.replayPayload);
          } finally {
            _replayingId = null;
          }
          if (_active.isEmpty || _active.last.id != entry.id) break;
        }
      }
      return activeIds;
    } finally {
      _restoring = false;
    }
  }

  void _removed(Route<dynamic> route) {
    final index = _active.indexWhere((entry) => identical(entry.route, route));
    if (index == -1) return;
    final entry = _active.removeAt(index);
    entry.closed = true;
    _notify();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _removed(route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _removed(route);
  }

  void _notify() {
    if (_disposed || _restoring || _notificationPending) return;
    _notificationPending = true;
    // Navigator observers can run while the Navigator is locked.
    scheduleMicrotask(() {
      _notificationPending = false;
      if (!_disposed && !_restoring) onChanged();
    });
  }

  void _prune() {
    // Bound the number of detached view factories and their form controllers.
    // Don't discard a view while it's actually on screen.
    final active = _active.toSet();
    for (final entry in _entries.values.toList()) {
      if (active.contains(entry) || (entry.closed && !entry.result.isCompleted)) continue;
      final hasReplayer = _replayers.containsKey((entry.scope, entry.name));
      if ((!entry.canRestore && !hasReplayer) || _entries.length > 48) {
        _entries.remove(entry.id);
        entry.cancel();
      }
    }
  }

  void discardSuspendedForms() {
    final active = _active.toSet();
    for (final entry in _entries.values.toList()) {
      if (!active.contains(entry) && entry.suspended && !entry.standalone) {
        _entries.remove(entry.id);
        entry.cancel();
      }
    }
  }

  /// Drop suspended views on auth/account changes. A history entry must
  /// never grant access to an old account's forms or checkout.
  void reset() {
    restore(const []);
    for (final entry in _entries.values) {
      entry.cancel();
    }
    _entries.clear();
    _replayers.clear();
  }

  void disposeHistory() {
    _disposed = true;
    for (final entry in _entries.values) {
      entry.cancel();
    }
    _entries.clear();
    _replayers.clear();
    _active.clear();
    _suspended.clear();
  }
}

class _HistoryReplayer {
  const _HistoryReplayer(this.owner, this.open);
  final BuildContext owner;
  final void Function(Object?) open;
}

class _HistoryEntry<T> {
  _HistoryEntry(this.id, this.name, this.owner, this.scope, this.createRoute,
      this.standalone, this.replayPayload)
      : ownerRoute = ModalRoute.of(owner);

  final String id;
  final String name;
  final Object? replayPayload;
  final BuildContext owner;
  final Object scope;
  final Route<dynamic>? ownerRoute;
  final Route<T> Function(BuildContext) createRoute;
  final bool standalone;
  final result = Completer<T?>();
  Route<T>? route;
  bool suspended = false;
  bool closed = false;

  // Standalone informational screens have no pending caller-side form
  // result and can be freshly built even after their original owner unmounts.
  bool get canRestore => standalone ||
      (suspended && !closed && !result.isCompleted && owner.mounted &&
          (ownerRoute?.isActive ?? true));

  void cancel() {
    if (result.isCompleted) return;
    final lastRoute = route;
    if ((suspended || closed) && lastRoute is TransitionRoute<T>) {
      lastRoute.completed.then((_) {
        if (!result.isCompleted) result.complete(null);
      });
    } else {
      result.complete(null);
    }
  }
}

class AppHistoryScope extends InheritedWidget {
  const AppHistoryScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final AppHistoryController controller;

  static AppHistoryController? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppHistoryScope>()?.controller;

  @override
  bool updateShouldNotify(AppHistoryScope oldWidget) =>
      controller != oldWidget.controller;
}

/// All callers still receive their typed Navigator result. In isolated
/// widgets/tests outside Workfolio, use Flutter's normal Navigator.
void registerHistoryReplayer(
  BuildContext context,
  String name,
  void Function(Object?) open,
) {
  AppHistoryScope.maybeOf(context)?.registerReplayer(context, name, open);
}

Future<T?> pushHistoryRoute<T>(
  BuildContext context, {
  required String name,
  required Route<T> Function(BuildContext) createRoute,
  bool standalone = false,
  Object? replayPayload,
}) {
  final history = AppHistoryScope.maybeOf(context);
  if (history == null) {
    final route = createRoute(context);
    return Navigator.of(context, rootNavigator: true).push<T>(route).then(
      (result) async {
        if (route is TransitionRoute<T>) await route.completed;
        return result;
      },
    );
  }
  return history.push<T>(context, name, createRoute,
      standalone: standalone, replayPayload: replayPayload);
}

Future<T?> showHistoryDialog<T>({
  required BuildContext context,
  required String historyName,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  bool useSafeArea = true,
  bool standalone = false,
  Object? replayPayload,
}) {
  return pushHistoryRoute<T>(
    context,
    name: historyName,
    standalone: standalone,
    replayPayload: replayPayload,
    createRoute: (routeContext) => DialogRoute<T>(
      context: routeContext,
      builder: builder,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor ?? Colors.black54,
      useSafeArea: useSafeArea,
    ),
  );
}

Future<T?> showHistoryBottomSheet<T>({
  required BuildContext context,
  required String historyName,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  Color? backgroundColor,
  Clip? clipBehavior,
  ShapeBorder? shape,
  bool showDragHandle = false,
  bool standalone = false,
  Object? replayPayload,
}) {
  // Material's native bottom-sheet route retains the same responsive
  // layout, swipe-to-dismiss and modal barrier behavior.
  return pushHistoryRoute<T>(
    context,
    name: historyName,
    standalone: standalone,
    replayPayload: replayPayload,
    createRoute: (routeContext) => ModalBottomSheetRoute<T>(
      builder: builder,
      isScrollControlled: isScrollControlled,
      backgroundColor: backgroundColor,
      clipBehavior: clipBehavior,
      shape: shape,
      showDragHandle: showDragHandle,
      modalBarrierColor: Colors.black54,
      barrierLabel: MaterialLocalizations.of(routeContext).modalBarrierDismissLabel,
    ),
  );
}

Future<DateTime?> showHistoryDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) => showHistoryDialog<DateTime>(
  context: context,
  historyName: 'date-picker',
  builder: (_) => DatePickerDialog(
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
  ),
);
