import 'package:flutter/material.dart';

import 'common.dart';

/// The same visual measurements and colors as the browser camera panel in
/// web/workfolio-permissions.js. This style does not grant any permissions.
class MediaPermissionStyle {
  static const maxWidth = 540.0;
  static const radius = 24.0;
  static const padding = 20.0;
  static const barrierColor = Color(0xb80c192b);
  static const buttonRadius = 12.0;
  static const actionHeight = 44.0;
  static const actionGap = 9.0;

  static bool _dark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
  static Color panel(BuildContext context) =>
      _dark(context) ? const Color(0xff192b40) : const Color(0xfff7fbff);
  static Color text(BuildContext context) =>
      _dark(context) ? const Color(0xfff5f9fd) : const Color(0xff192b40);
  static Color accent(BuildContext context) =>
      _dark(context) ? const Color(0xffb9daff) : const Color(0xff0f357d);
  static Color primaryText(BuildContext context) =>
      _dark(context) ? const Color(0xff0f357d) : Colors.white;
  static Color secondaryFill(BuildContext context) =>
      _dark(context) ? const Color(0xff263a52) : Colors.white;
  static Color line(BuildContext context) =>
      _dark(context) ? const Color(0xff516982) : const Color(0xffb7cadf);

  static TextStyle title(BuildContext context) => TextStyle(
    fontSize: 22.5,
    fontFamily: 'Roboto',
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: accent(context),
  );

  static TextStyle body(BuildContext context) => TextStyle(
    fontSize: 15,
    fontFamily: 'Roboto',
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: text(context),
  );
}

class MediaPermissionAction extends StatelessWidget {
  const MediaPermissionAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final accent = MediaPermissionStyle.accent(context);
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(
        Radius.circular(MediaPermissionStyle.buttonRadius),
      ),
    );
    const minimumSize = Size(0, MediaPermissionStyle.actionHeight);
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    const labelStyle = TextStyle(
      fontFamily: 'Roboto',
      fontSize: 15,
      fontWeight: FontWeight.w600,
      height: 1.3,
    );
    final child = AppText(label, textAlign: TextAlign.center);
    final content = icon == null
        ? child
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19),
              const SizedBox(width: 9),
              Flexible(child: child),
            ],
          );
    if (primary) {
      return FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: MediaPermissionStyle.primaryText(context),
          elevation: 0,
          minimumSize: minimumSize,
          padding: padding,
          shape: shape,
          textStyle: labelStyle,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: content,
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: MediaPermissionStyle.secondaryFill(context),
        foregroundColor: accent,
        side: BorderSide(color: MediaPermissionStyle.line(context)),
        minimumSize: minimumSize,
        padding: padding,
        shape: shape,
        textStyle: labelStyle,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: content,
    );
  }
}

/// A roomy desktop permission prompt that scrolls rather than overflowing on
/// a small screen or when the user's accessibility text size is increased.
class MediaPermissionDialog extends StatelessWidget {
  const MediaPermissionDialog({
    super.key,
    required this.title,
    this.description,
    required this.actions,
    this.error,
  });

  final String title;
  final String? description;
  final List<Widget> actions;
  final String? error;

  @override
  Widget build(BuildContext context) => Dialog(
    key: const ValueKey('workfolio-media-permission-panel'),
    alignment: Alignment.center,
    insetPadding: const EdgeInsets.all(12),
    constraints: const BoxConstraints(maxWidth: MediaPermissionStyle.maxWidth),
    backgroundColor: MediaPermissionStyle.panel(context),
    surfaceTintColor: Colors.transparent,
    elevation: 16,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(
        Radius.circular(MediaPermissionStyle.radius),
      ),
    ),
    child: SizedBox(
      key: const ValueKey('workfolio-media-permission-surface'),
      width: MediaPermissionStyle.maxWidth,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(MediaPermissionStyle.padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: AppText(title, style: MediaPermissionStyle.title(context)),
            ),
            if (description != null) ...[
              const SizedBox(height: 16),
              AppText(description!, style: MediaPermissionStyle.body(context)),
              const SizedBox(height: 22),
            ] else
              const SizedBox(height: 20),
            for (var i = 0; i < actions.length; i++) ...[
              if (i != 0)
                const SizedBox(height: MediaPermissionStyle.actionGap),
              actions[i],
            ],
            if (error != null) ...[
              const SizedBox(height: 12),
              AppText(
                error!,
                style: MediaPermissionStyle.body(context).copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
