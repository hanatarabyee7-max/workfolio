import 'package:flutter/material.dart';

import 'common.dart';

/// One lightweight visual system for the editable forms. Compact navigation,
/// search and message-composer controls keep their own density/shape.
abstract final class WorkfolioFormDesign {
  static bool dark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color panel(BuildContext context) =>
      dark(context) ? const Color(0xff192a3d) : Colors.white;

  static Color field(BuildContext context) =>
      dark(context) ? const Color(0xff243b54) : const Color(0xffe8f1f9);

  static Color accent(BuildContext context) => dark(context) ? sky : navy;

  static Color line(BuildContext context) => dark(context)
      ? const Color(0xff506981)
      : const Color(0xffb8c9d9);

  static ButtonStyle primaryAction() => FilledButton.styleFrom(
    backgroundColor: navy,
    foregroundColor: Colors.white,
    minimumSize: const Size(0, 44),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  );

  static TextStyle label(BuildContext context) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Theme.of(context).colorScheme.onSurface,
  );

  static TextStyle value(BuildContext context) => TextStyle(
    fontSize: 17,
    color: Theme.of(context).colorScheme.onSurface,
  );

  // Material dropdowns have their own InkWell in addition to InputDecorator.
  // Scope the removal of grey pointer overlays to these form controls.
  static Widget dropdown(BuildContext context, Widget child) => Theme(
    data: Theme.of(context).copyWith(
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
    ),
    child: child,
  );

  static UnderlineInputBorder _border(Color color, [double width = 1]) =>
      UnderlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(11)),
        borderSide: BorderSide(color: color, width: width),
      );

  /// Preserve the caller's labels, hints, icons, prefixes, helper/error text,
  /// and validation behavior. Only the visual treatment changes.
  static InputDecoration decoration(
    BuildContext context, [
    InputDecoration base = const InputDecoration(),
  ]) {
    final error = Theme.of(context).colorScheme.error;
    final normal = _border(line(context));
    return base.copyWith(
      filled: true,
      fillColor: field(context),
      // Keep the soft background unchanged under the pointer or on focus.
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      border: normal,
      enabledBorder: normal,
      disabledBorder: _border(line(context).withValues(alpha: .45)),
      focusedBorder: _border(accent(context), 1.6),
      errorBorder: _border(error),
      focusedErrorBorder: _border(error, 1.6),
      floatingLabelBehavior: base.floatingLabelBehavior ??
          FloatingLabelBehavior.always,
      labelStyle: label(context),
      // Flutter scales floating labels to 75%; 21 becomes ~16 on screen.
      floatingLabelStyle: label(context).copyWith(
        fontSize: 21,
        color: accent(context),
      ),
      hintStyle: TextStyle(
        fontSize: 16,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      helperStyle: TextStyle(
        fontSize: 14,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      errorStyle: TextStyle(fontSize: 14, color: error),
      contentPadding: base.contentPadding ??
          const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    );
  }
}

/// Consistent external label for redesigned forms. The field retains an
/// accessible label, even when there is no floating Material label.
class WorkfolioFieldLabel extends StatelessWidget {
  const WorkfolioFieldLabel({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(
        child: AppText(label, style: WorkfolioFormDesign.label(context)),
      ),
      const SizedBox(height: 8),
      Semantics(label: appString(context, label), child: child),
    ],
  );
}
