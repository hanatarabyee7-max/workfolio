import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/account_store.dart';
import '../data/browser_bridge.dart';
import '../data/feature_integrations.dart';
import 'common.dart';
import 'media_permission_dialog.dart';

String notificationStatusMessage(String status) => switch (status) {
  'enabled' => 'Notifications enabled.',
  'granted' => 'Browser access allowed. Push delivery will be available after backend integration.',
  'delivery-error' => 'Browser access is allowed, but push registration failed. Try again later.',
  'denied' => 'Notifications are blocked. Change access in your browser settings.',
  'unsupported' => 'This browser does not support notifications. On iOS, add Workfolio to your Home Screen.',
  _ => 'Notification permission was not granted.',
};

Future<String> requestNotificationAccess() async {
  final status = await enableBrowserNotifications();
  final prefs = await SharedPreferences.getInstance();
  if (status == 'granted') {
    final delivery = FeatureIntegrations.instance.setPushDeliveryEnabled;
    if (delivery != null) {
      try {
        await delivery(true);
        await prefs.setBool('settings_push_notifications', true);
        return 'enabled';
      } catch (_) {
        await prefs.setBool('settings_push_notifications', false);
        return 'delivery-error';
      }
    }
    // Permission is real, delivery is not yet connected.
    await prefs.setBool('settings_push_notifications', true);
  } else {
    await prefs.setBool('settings_push_notifications', false);
  }
  return status;
}

class NotificationPermissionAnchor extends StatefulWidget {
  const NotificationPermissionAnchor({super.key, required this.prompt, required this.child});
  final bool prompt;
  final Widget child;
  @override
  State<NotificationPermissionAnchor> createState() => _NotificationPermissionAnchorState();
}

class _NotificationPermissionAnchorState extends State<NotificationPermissionAnchor> {
  final controller = MenuController();
  bool checked = false;
  bool busy = false;

  String get key => 'notification_prompt_v2_${AccountStore.instance.accountEmail.toLowerCase()}';

  @override
  void initState() {
    super.initState();
    maybePrompt();
  }

  @override
  void didUpdateWidget(covariant NotificationPermissionAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.prompt && widget.prompt) maybePrompt();
  }

  void maybePrompt() {
    if (!kIsWeb || !widget.prompt || checked || AccountStore.instance.accountEmail.isEmpty) return;
    checked = true;
    final promptKey = key;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted || !widget.prompt || key != promptKey ||
          prefs.getBool(promptKey) == true) return;
      // Don't ask an already-authorized browser for access again.
      if (browserNotificationPermission == 'granted' &&
          prefs.getBool('settings_push_notifications') == true) return;
      controller.open();
    });
  }

  Future<void> dismiss() async {
    final promptKey = key;
    controller.close();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(promptKey, true);
  }

  Future<void> enable() async {
    if (busy) return;
    setState(() => busy = true);
    String status;
    try { status = await requestNotificationAccess(); }
    catch (_) { status = 'error'; }
    if (!mounted) return;
    setState(() => busy = false);
    await dismiss();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: AppText(notificationStatusMessage(status))));
  }

  @override
  Widget build(BuildContext context) {
    final panel = MediaPermissionStyle.panel(context);
    final accent = MediaPermissionStyle.accent(context);
    final width = (MediaQuery.sizeOf(context).width - 24)
        .clamp(0.0, 400.0).toDouble();
    return MenuAnchor(
      controller: controller,
      alignmentOffset: const Offset(0, 8),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(panel),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(4.0),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MediaPermissionStyle.radius),
        )),
        side: WidgetStatePropertyAll(BorderSide(
          color: accent.withValues(alpha: .18),
        )),
      ),
      menuChildren: [
        SizedBox(
          width: width,
          child: Padding(
            padding: const EdgeInsets.all(MediaPermissionStyle.padding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: sky.withValues(alpha: .20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.notifications_none_rounded, color: accent, size: 24),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppText(
                        'Enable notifications',
                        style: MediaPermissionStyle.title(context).copyWith(fontSize: 18),
                      ),
                    ),
                    IconButton(
                      tooltip: appString(context, 'Close'),
                      onPressed: busy ? null : dismiss,
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                AppText(
                  'Get alerts for messages, opportunities and account updates.',
                  style: MediaPermissionStyle.body(context),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      MediaPermissionAction(
                        label: 'Not now',
                        onPressed: busy ? null : dismiss,
                      ),
                      MediaPermissionAction(
                        label: busy ? 'Requesting access…' : 'Allow',
                        primary: true,
                        onPressed: busy ? null : enable,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      builder: (context, _, child) => widget.child,
    );
  }
}
