import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/common.dart';
import '../widgets/notification_permission.dart';
import '../data/feature_integrations.dart';
import 'package:flutter/foundation.dart';
import 'settings/settings_detail_screens.dart';
import 'settings/privacy_popups.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.textScale,
    required this.onTextScaleChanged,
    required this.language,
    required this.onLanguageChanged,
    required this.darkMode,
    required this.onDarkModeChanged,
    this.onPrivacyPopup,
  });

  final double textScale;
  final ValueChanged<double> onTextScaleChanged;

  final String language;
  final ValueChanged<String> onLanguageChanged;
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;
  final ValueChanged<SettingsPrivacyPopup>? onPrivacyPopup;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool emailUpdates = true;
  bool pushNotifications = true;
  bool messagesOnly = false;

  bool showAvailability = true;

  bool _loading = true;

  String get fontSizeLabel {
    if (widget.textScale < .95) return 'Small';
    if (widget.textScale > 1.05) return 'Large';
    return 'Medium';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      emailUpdates = p.getBool('settings_email_updates') ?? true;
      pushNotifications = p.getBool('settings_push_notifications') ?? false;
      messagesOnly = p.getBool('settings_messages_only') ?? false;

      showAvailability = p.getBool('settings_show_availability') ?? true;

      _loading = false;
    });
  }

  Future<void> _saveBool(String key, bool value, VoidCallback update) async {
    setState(update);

    final p = await SharedPreferences.getInstance();
    await p.setBool(key, value);
  }

  void _open(Widget page) {
    showHistoryDialog<void>(
      historyName: 'settings-detail',
      standalone: true,
      context: context,
      barrierDismissible: false,
      builder: (_) => page,
    );
  }

  void _openPrivacyPopup(SettingsPrivacyPopup popup) {
    final open = widget.onPrivacyPopup;
    if (open != null) {
      open(popup);
    } else {
      _open(buildSettingsPrivacyPopup(context, popup));
    }
  }

  @override
  Widget build(BuildContext context) {
    const labels = _SettingsLabels.en;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return PageFrame(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          final isWide = availableWidth >= 850;
          const spacing = 22.0;

          final sectionWidth = isWide
              ? (availableWidth - spacing) / 2
              : availableWidth;

          return SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  labels.settings,
                  style: TextStyle(
                    fontSize: 28,
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : navy),
                    fontWeight: FontWeight.w800,
                    fontFamily: displayFont,
                    fontFamilyFallback: const ['Roboto', 'Arial'],
                  ),
                ),
                const SizedBox(height: 7),
                AppText(
                  labels.description,
                  style: TextStyle(
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? orange
                        : Colors.black54),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 26),
                Wrap(
                  spacing: spacing,
                  runSpacing: 25,
                  children: [
                    SizedBox(
                      width: sectionWidth,
                      child: _section(
                        labels.account,
                        labels.accountSub,
                        Column(
                          children: [
                            _tile(
                              Icons.person_outline,
                              labels.personal,
                              labels.personalSub,
                              () => _open(
                                const PersonalInfoScreen(arabic: false),
                              ),
                            ),
                            _divider(),
                            _tile(
                              Icons.lock_outline,
                              labels.security,
                              labels.securitySub,
                              () => _open(const SecurityScreen(arabic: false)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: sectionWidth,
                      child: _section(
                        labels.notifications,
                        labels.notificationsSub,
                        Column(
                          children: [
                            _switch(
                              Icons.notifications_active_outlined,
                              labels.push,
                              labels.pushSub,
                              pushNotifications,
                              (v) async {
                                if (!kIsWeb) {
                                  await _saveBool('settings_push_notifications', v, () => pushNotifications = v);
                                  return;
                                }
                                try {
                                  if (v) {
                                    final status = await requestNotificationAccess();
                                    if (mounted) {
                                      setState(() => pushNotifications = status == 'enabled' || status == 'granted');
                                      _message(labels.notifications, notificationStatusMessage(status));
                                    }
                                  } else {
                                    await FeatureIntegrations.instance.setPushDeliveryEnabled?.call(false);
                                    if (mounted) {
                                      await _saveBool('settings_push_notifications', false, () => pushNotifications = false);
                                      if (mounted) _message(labels.notifications, 'Notifications are turned off in Workfolio. Browser permission can be changed in browser settings.');
                                    }
                                  }
                                } catch (_) {
                                  if (mounted) _message(labels.notifications, 'Could not update notifications. Try again.');
                                }
                              },
                            ),
                            _divider(),
                            _switch(
                              Icons.email_outlined,
                              labels.email,
                              labels.emailSub,
                              emailUpdates,
                              (v) => _saveBool(
                                'settings_email_updates',
                                v,
                                () => emailUpdates = v,
                              ),
                            ),
                            _divider(),
                            _switch(
                              Icons.chat_bubble_outline,
                              labels.messagesOnly,
                              labels.messagesOnlySub,
                              messagesOnly,
                              (v) => _saveBool(
                                'settings_messages_only',
                                v,
                                () => messagesOnly = v,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: sectionWidth,
                      child: _section(
                        labels.privacy,
                        labels.privacySub,
                        Column(
                          children: [
                            _switch(
                              Icons.work_outline,
                              labels.availability,
                              labels.availabilitySub,
                              showAvailability,
                              (v) => _saveBool(
                                'settings_show_availability',
                                v,
                                () => showAvailability = v,
                              ),
                            ),
                            _divider(),
                            _tile(
                              Icons.block,
                              'Blocked users',
                              'People you blocked',
                              () => _openPrivacyPopup(SettingsPrivacyPopup.blockedUsers),
                            ),
                            _divider(),
                            _tile(
                              Icons.bookmark_border,
                              'Saved talent',
                              'Profiles you saved',
                              () => _openPrivacyPopup(SettingsPrivacyPopup.savedTalent),
                            ),
                            _divider(),
                            _tile(
                              Icons.bookmarks_outlined,
                              'Saved posts',
                              'Posts you saved',
                              () => _openPrivacyPopup(SettingsPrivacyPopup.savedPosts),
                            ),
                            _divider(),
                            _tile(
                              Icons.privacy_tip_outlined,
                              'Privacy Policy',
                              'Private messages, reports and safety alerts',
                              () => _openPrivacyPopup(SettingsPrivacyPopup.privacyPolicy),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: sectionWidth,
                      child: _section(
                        labels.preferences,
                        labels.preferencesSub,
                        Column(
                          children: [
                            SwitchListTile(
                              secondary: Icon(
                                widget.darkMode
                                    ? Icons.dark_mode_outlined
                                    : Icons.light_mode_outlined,
                                color:
                                    (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? sky
                                    : navy),
                              ),
                              title: const AppText('Dark mode'),
                              subtitle: AppText(
                                widget.darkMode
                                    ? 'Dark appearance is on'
                                    : 'Light appearance is on',
                              ),
                              value: widget.darkMode,
                              onChanged: widget.onDarkModeChanged,
                            ),
                            _divider(),
                            ListTile(
                              leading: Icon(
                                Icons.language,
                                color:
                                    (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? sky
                                    : navy),
                              ),
                              title: AppText(labels.language),
                              subtitle: AppText(widget.language),
                              trailing: DropdownButton<String>(
                                value: widget.language,
                                underline: const SizedBox.shrink(),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'English',
                                    child: AppText('English'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'العربية',
                                    child: AppText('العربية'),
                                  ),
                                ],
                                onChanged: (v) {
                                  if (v != null) {
                                    widget.onLanguageChanged(v);
                                  }
                                },
                              ),
                            ),
                            _divider(),
                            ListTile(
                              leading: Icon(
                                Icons.format_size,
                                color:
                                    (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? sky
                                    : navy),
                              ),
                              title: AppText(labels.fontSize),
                              subtitle: AppText(labels.fontSizeSub),
                              trailing: DropdownButton<String>(
                                value: fontSizeLabel,
                                underline: const SizedBox.shrink(),
                                items: [
                                  DropdownMenuItem(
                                    value: 'Small',
                                    child: AppText(labels.small),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Medium',
                                    child: AppText(labels.medium),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Large',
                                    child: AppText(labels.large),
                                  ),
                                ],
                                onChanged: (v) {
                                  if (v == null) return;

                                  const scales = {
                                    'Small': .9,
                                    'Medium': 1.0,
                                    'Large': 1.15,
                                  };

                                  widget.onTextScaleChanged(scales[v]!);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: sectionWidth,
                      child: _section(
                        labels.support,
                        labels.supportSub,
                        Column(
                          children: [
                            _tile(
                              Icons.help_outline,
                              labels.help,
                              labels.helpSub,
                              () =>
                                  _open(const HelpCenterScreen(arabic: false)),
                            ),
                            _divider(),
                            _tile(
                              Icons.feedback_outlined,
                              labels.feedback,
                              labels.feedbackSub,
                              () => _open(const FeedbackScreen(arabic: false)),
                            ),
                            _divider(),
                            _tile(
                              Icons.info_outline,
                              labels.about,
                              'Version 1.0.0',
                              () => _open(const AboutScreen(arabic: false)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                Wrap(
                  spacing: 15,
                  runSpacing: 5,
                  children: [
                    TextButton.icon(
                      onPressed: () => _confirm(
                        title: labels.logoutTitle,
                        message: labels.logoutMessage,
                        confirm: labels.logout,
                        action: () =>
                            _message(labels.logout, labels.logoutBackend),
                      ),
                      icon: Icon(
                        Icons.logout,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? sky
                            : orange),
                      ),
                      label: AppText(
                        labels.logout,
                        style: const TextStyle(color: orange),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          _open(const DeleteAccountScreen(arabic: false)),
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      label: AppText(
                        labels.deleteAccount,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _section(String title, String subtitle, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsHeading(title, subtitle),
        CardBox(padding: EdgeInsets.zero, child: content),
      ],
    );
  }

  Widget _divider() {
    return const Divider(height: 1, indent: 16, endIndent: 16);
  }

  Widget _tile(IconData icon, String title, String subtitle, VoidCallback tap) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        leading: Icon(
          icon,
          color: (Theme.of(context).brightness == Brightness.dark ? sky : navy),
        ),
        title: AppText(title),
        subtitle: AppText(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: tap,
      ),
    );
  }

  Widget _switch(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> changed,
  ) {
    return SwitchListTile(
      secondary: Icon(
        icon,
        color: (Theme.of(context).brightness == Brightness.dark ? sky : navy),
      ),
      title: AppText(title),
      subtitle: AppText(subtitle),
      value: value,
      onChanged: changed,
      activeThumbColor: navy,
    );
  }

  void _message(String title, String body) {
    showHistoryDialog<void>(
      historyName: 'settings-notice',
      standalone: true,
      context: context,
      builder: (c) => SettingsPopup(
        title: title,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const AppText('OK'),
          ),
        ],
        child: AppText(body),
      ),
    );
  }

  void _confirm({
    required String title,
    required String message,
    required String confirm,
    required VoidCallback action,
  }) {
    showHistoryDialog<void>(
      historyName: 'settings-confirmation',
      context: context,
      builder: (c) => SettingsPopup(
        title: title,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const AppText('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(c);
              action();
            },
            child: AppText(confirm, style: const TextStyle(color: orange)),
          ),
        ],
        child: AppText(message),
      ),
    );
  }
}

// SETTINGS HEADINGS

class SettingsHeading extends StatelessWidget {
  const SettingsHeading(this.title, this.subtitle, {super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
              fontFamily: displayFont,
              fontFamilyFallback: const ['Roboto', 'Arial'],
            ),
          ),
          const SizedBox(height: 4),
          AppText(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? orange
                  : Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}

// ENGLISH SETTINGS LABELS ONLY

class _SettingsLabels {
  const _SettingsLabels({
    required this.settings,
    required this.description,
    required this.account,
    required this.accountSub,
    required this.personal,
    required this.personalSub,
    required this.security,
    required this.securitySub,
    required this.notifications,
    required this.notificationsSub,
    required this.push,
    required this.pushSub,
    required this.email,
    required this.emailSub,
    required this.messagesOnly,
    required this.messagesOnlySub,
    required this.privacy,
    required this.privacySub,
    required this.availability,
    required this.availabilitySub,
    required this.preferences,
    required this.preferencesSub,
    required this.language,
    required this.fontSize,
    required this.fontSizeSub,
    required this.small,
    required this.medium,
    required this.large,
    required this.support,
    required this.supportSub,
    required this.help,
    required this.helpSub,
    required this.feedback,
    required this.feedbackSub,
    required this.about,
    required this.logout,
    required this.logoutTitle,
    required this.logoutMessage,
    required this.logoutBackend,
    required this.deleteAccount,
  });

  final String settings,
      description,
      account,
      accountSub,
      personal,
      personalSub,
      security,
      securitySub,
      notifications,
      notificationsSub,
      push,
      pushSub,
      email,
      emailSub,
      messagesOnly,
      messagesOnlySub,
      privacy,
      privacySub,
      availability,
      availabilitySub,
      preferences,
      preferencesSub,
      language,
      fontSize,
      fontSizeSub,
      small,
      medium,
      large,
      support,
      supportSub,
      help,
      helpSub,
      feedback,
      feedbackSub,
      about,
      logout,
      logoutTitle,
      logoutMessage,
      logoutBackend,
      deleteAccount;

  static const en = _SettingsLabels(
    settings: 'Settings',
    description: 'Manage your account, preferences, and privacy.',
    account: 'Account',
    accountSub: 'Your Workfolio account details',
    personal: 'Personal information',
    personalSub: 'Edit your profile details',
    security: 'Password and security',
    securitySub: 'Manage your password and sign-in options',
    notifications: 'Notifications',
    notificationsSub: 'Choose what you hear about',
    push: 'Push notifications',
    pushSub: 'Updates about messages, jobs, and activity',
    email: 'Email updates',
    emailSub: 'Recommendations and product news',
    messagesOnly: 'Messages only',
    messagesOnlySub: 'Limit push alerts to direct messages',
    privacy: 'Privacy',
    privacySub: 'Control what other people can see',
    availability: 'Show availability',
    availabilitySub: 'Let clients know you are open to opportunities',
    preferences: 'Preferences',
    preferencesSub: 'Customize your Workfolio experience',
    language: 'Language',
    fontSize: 'Font size',
    fontSizeSub: 'Adjust text size across the app',
    small: 'Small',
    medium: 'Medium',
    large: 'Large',
    support: 'Support',
    supportSub: 'We are here if you need a hand',
    help: 'Help center',
    helpSub: 'Find answers to common questions',
    feedback: 'Send feedback',
    feedbackSub: 'Tell us what we can improve',
    about: 'About Workfolio',
    logout: 'Log out',
    logoutTitle: 'Log out?',
    logoutMessage: 'Are you sure you want to log out of Workfolio?',
    logoutBackend:
        'Authentication is not connected yet. Connect the logout action to your backend to end the real session.',
    deleteAccount: 'Delete account',
  );
}
