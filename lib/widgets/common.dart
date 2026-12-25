import 'dart:async';
import 'dart:ui' show DisplayFeatureState, DisplayFeatureType, ImageFilter;
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'localized_text.dart';

export 'localized_text.dart';

enum Section {
  feed,
  profile,
  jobs,
  search,
  workspace,
  business,
  hiring,
  messages,
  notifications,
  consultations,
  settings,
}

const navy = Color(0xff0f357d);

const orange = Color(0xffe4572b);

const sky = Color(0xff74b4da);

const canvas = Color(0xffebebeb);

const ink = Color(0xff23344d);

const displayFont = 'scale-variable';

// Use the physical screen so rotation, the keyboard and a narrow desktop
// window do not switch the rendering policy while a form is being edited.
bool isPhone(BuildContext context) {
  final platform = Theme.of(context).platform;
  if (platform != TargetPlatform.iOS && platform != TargetPlatform.android) {
    return false;
  }
  final display = View.of(context).display;
  return display.size.shortestSide / display.devicePixelRatio < 600;
}

// Keep the form and background mounted as the browser reports keyboard insets.
class FormViewport extends StatelessWidget {
  const FormViewport({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (!isPhone(context)) return child;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: child,
    );
  }
}

Route<bool> formRoute(
  BuildContext context,
  WidgetBuilder builder, {
  bool allowSnapshotting = true,
}) {
  if (!isPhone(context)) {
    return MaterialPageRoute<bool>(
      builder: builder,
      allowSnapshotting: allowSnapshotting,
    );
  }
  return PageRouteBuilder<bool>(
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    pageBuilder: (context, _, _) => builder(context),
  );
}

class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, this.isDark = false});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (!isPhone(context)) return _MovingBackground(isDark: isDark);
    return RepaintBoundary(
      child: CustomPaint(
        painter: _LiquidBackgroundPainter(dark: isDark, phase: 0),
        isComplex: true,
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _MovingBackground extends StatefulWidget {
  const _MovingBackground({required this.isDark});
  final bool isDark;

  @override
  State<_MovingBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<_MovingBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _motion,
      builder: (context, _) => CustomPaint(
        painter: _LiquidBackgroundPainter(
          dark: widget.isDark,
          phase: _motion.value * math.pi * 2,
        ),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

class _LiquidBackgroundPainter extends CustomPainter {
  const _LiquidBackgroundPainter({required this.dark, required this.phase});

  final bool dark;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dark
            ? const [Color(0xff0f357d), Color(0xff14294f), Color(0xff101722)]
            : const [Color(0xfff4f8fc), Color(0xffe5eff8), Color(0xfff8fbff)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, base);

    final w = size.width;
    final h = size.height;
    final drift = math.sin(phase);
    final counterDrift = math.cos(phase * .73);

    // Broad, overlapping ribbons recreate the folded liquid surface in the video.
    void fold({
      required double y,
      required double height,
      required double bend,
      required double driftFactor,
      required Color color,
      required double opacity,
      bool shadow = false,
    }) {
      final shift = drift * driftFactor * h;
      final wave = counterDrift * driftFactor * h * .55;
      final path = Path()
        ..moveTo(-.18 * w, (y + .04) * h + shift)
        ..cubicTo(
          .10 * w,
          (y - bend) * h + wave,
          .32 * w,
          (y + height + bend) * h - shift,
          .52 * w,
          (y + height * .52) * h + wave,
        )
        ..cubicTo(
          .75 * w,
          (y + height * .05) * h - wave,
          .91 * w,
          (y - bend * .55) * h + shift,
          1.18 * w,
          (y + height * .28) * h - wave,
        )
        ..lineTo(1.18 * w, (y + height * 1.42) * h - wave)
        ..cubicTo(
          .90 * w,
          (y + height * 1.02) * h + shift,
          .73 * w,
          (y + height * 1.48) * h - wave,
          .48 * w,
          (y + height * 1.08) * h + shift,
        )
        ..cubicTo(
          .24 * w,
          (y + height * .72) * h - shift,
          .05 * w,
          (y + height * 1.35) * h + wave,
          -.18 * w,
          (y + height * .98) * h - shift,
        )
        ..close();
      final colors = shadow
          ? [
              const Color(0xff0a2455).withValues(alpha: opacity),
              const Color(0xff0f357d).withValues(alpha: opacity * .58),
            ]
          : [
              color.withValues(alpha: opacity),
              color.withValues(alpha: opacity * .58),
              color.withValues(alpha: opacity * .08),
            ];
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ).createShader(path.getBounds())
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28),
      );
    }

    fold(
      y: .04,
      height: .30,
      bend: .20,
      driftFactor: .035,
      color: sky,
      opacity: dark ? .40 : .48,
    );
    fold(
      y: .28,
      height: .25,
      bend: .17,
      driftFactor: -.045,
      color: dark ? sky : const Color(0xffc7dfed),
      opacity: dark ? .38 : .56,
      shadow: dark,
    );
    fold(
      y: .55,
      height: .29,
      bend: .22,
      driftFactor: .052,
      color: dark ? sky : const Color(0xffd1e5f0),
      opacity: dark ? .31 : .48,
      shadow: dark,
    );
    fold(
      y: .80,
      height: .23,
      bend: .16,
      driftFactor: -.03,
      color: orange,
      opacity: dark ? .15 : .13,
    );

    // Soft curved ridges provide the bright liquid highlights.
    for (var i = 0; i < 3; i++) {
      final offset = i * .28;
      final ridge = Path()
        ..moveTo(-.1 * w, h * (.18 + offset + drift * .035))
        ..cubicTo(
          .22 * w,
          h * (.02 + offset + counterDrift * .045),
          .45 * w,
          h * (.48 + offset - drift * .04),
          .66 * w,
          h * (.27 + offset + counterDrift * .04),
        )
        ..cubicTo(
          .86 * w,
          h * (.10 + offset + drift * .04),
          1.05 * w,
          h * (.25 + offset - counterDrift * .04),
          1.12 * w,
          h * (.34 + offset),
        );
      canvas.drawPath(
        ridge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(16, w * .035)
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: [
              sky.withValues(alpha: dark ? .025 : .12),
              sky.withValues(alpha: dark ? .30 : .24),
              sky.withValues(alpha: dark ? .02 : .06),
            ],
          ).createShader(Offset.zero & size)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
      );
    }

    final wash = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          -.6 + .25 * math.sin(phase * .38),
          -.7 + .2 * math.cos(phase * .55),
        ),
        radius: 1.4,
        colors: [
          Colors.white.withValues(alpha: dark ? .055 : .18),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, wash);
  }

  @override
  bool shouldRepaint(covariant _LiquidBackgroundPainter oldDelegate) =>
      oldDelegate.dark != dark || oldDelegate.phase != phase;
}

class Glow extends StatelessWidget {
  const Glow({super.key, required this.color, required this.size});
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => ImageFiltered(
    imageFilter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.initials,
    this.size = 44,
    this.color,
    this.image,
  });
  final String initials;
  final double size;
  final Color? color;
  final ImageProvider? image;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: color ?? const Color(0xffd9e9f5),
    backgroundImage: image,
    child: image == null
        ? AppText(
            initials,
            style: TextStyle(
              color: navy,
              fontSize: size * .29,
              fontWeight: FontWeight.bold,
              fontFamily: displayFont,
              fontFamilyFallback: const ['Roboto', 'Arial'],
            ),
          )
        : null,
  );
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    child: CustomPaint(
      size: Size(size, size / 1.68),
      painter: WorkfolioLogoPainter(),
    ),
  );
}

class WorkfolioLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 60);
    final paint = Paint()
      ..color = navy
      ..style = PaintingStyle.fill;
    final main = Path()
      ..moveTo(3, 29)
      ..cubicTo(0, 36, 0, 44, 2, 50)
      ..cubicTo(5, 57, 12, 60, 19, 58)
      ..cubicTo(26, 56, 30, 47, 35, 40)
      ..cubicTo(40, 33, 45, 29, 49, 30)
      ..cubicTo(53, 31, 54, 35, 52, 41)
      ..cubicTo(50, 48, 48, 54, 52, 58)
      ..cubicTo(56, 62, 62, 59, 67, 53)
      ..cubicTo(73, 44, 78, 33, 85, 28)
      ..cubicTo(90, 24, 94, 24, 98, 23)
      ..cubicTo(100, 22, 100, 20, 100, 17)
      ..lineTo(100, 8)
      ..cubicTo(100, 3, 99, 1, 96, 1)
      ..cubicTo(88, 0, 82, 3, 76, 7)
      ..cubicTo(69, 12, 64, 21, 58, 27)
      ..cubicTo(54, 31, 49, 30, 46, 27)
      ..cubicTo(42, 23, 44, 17, 47, 9)
      ..cubicTo(49, 4, 51, 1, 50, 0)
      ..cubicTo(47, -1, 42, 1, 38, 4)
      ..cubicTo(30, 10, 24, 20, 19, 27)
      ..cubicTo(16, 31, 12, 32, 9, 30)
      ..cubicTo(6, 29, 5, 26, 4, 25)
      ..cubicTo(3, 26, 3, 27, 3, 29)
      ..close();
    final accent = Path()
      ..moveTo(8, 9)
      ..cubicTo(5, 9, 4, 11, 2, 15)
      ..lineTo(0, 20)
      ..cubicTo(0, 22, 1, 23, 2, 21)
      ..cubicTo(4, 17, 6, 13, 8, 9)
      ..close();
    canvas.drawPath(main, paint);
    canvas.drawPath(accent, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant WorkfolioLogoPainter oldDelegate) => false;
}

EdgeInsets pageInsets(BuildContext context) =>
    EdgeInsets.all(FoldableLayout.hasFoldFeature(context) ? 12 : 28);

// The text field handles each edit synchronously. Only the expensive result
// list refresh waits for a pause in typing.
mixin SearchRefresh<T extends StatefulWidget> on State<T> {
  Timer? _pendingRefresh;
  void refreshSearch(String query) {
    _pendingRefresh?.cancel();
    if (!isPhone(context) || query.isEmpty) {
      setState(() {});
      return;
    }
    _pendingRefresh = Timer(const Duration(milliseconds: 135), () {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _pendingRefresh?.cancel();
    super.dispose();
  }
}

class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: pageInsets(context),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: child,
      ),
    ),
  );
}

/// Uses fold and hinge data supplied by Android/iOS instead of guessing a
/// device model from its viewport width. Closed foldables keep the phone layout;
/// the unfolded, wider screen can use the extra space.
abstract final class FoldableLayout {
  static bool hasFoldFeature(BuildContext context) =>
      MediaQuery.of(context).displayFeatures.any(
        (feature) =>
            feature.type == DisplayFeatureType.fold ||
            feature.type == DisplayFeatureType.hinge,
      );

  static bool isOpen(BuildContext context) {
    final media = MediaQuery.of(context);
    final hasFold = media.displayFeatures.any(
      (feature) =>
          (feature.type == DisplayFeatureType.fold ||
              feature.type == DisplayFeatureType.hinge) &&
          feature.state == DisplayFeatureState.postureFlat,
    );
    return hasFold && media.size.width >= 600;
  }
}

class ExpandedIf extends StatelessWidget {
  const ExpandedIf({super.key, required this.narrow, required this.child});
  final bool narrow;
  final Widget child;
  @override
  Widget build(BuildContext context) => narrow
      ? SizedBox(width: double.infinity, child: child)
      : Expanded(child: child);
}

class CardBox extends StatelessWidget {
  const CardBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) =>
      GlassSurface(padding: padding, child: child);
}

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 18,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        enabled: !isPhone(context),
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [
                      const Color(0xffedf5ff).withValues(alpha: .20),
                      const Color(0xff202b3a).withValues(alpha: .36),
                      const Color(0xff182536).withValues(alpha: .28),
                    ]
                  : [
                      Colors.white.withValues(alpha: .70),
                      const Color(0xffeaf5ff).withValues(alpha: .50),
                      Colors.white.withValues(alpha: .60),
                    ],
            ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: Colors.white.withValues(alpha: dark ? .34 : .96),
            ),
            boxShadow: [
              BoxShadow(
                color: navy.withValues(alpha: dark ? .22 : .10),
                blurRadius: isPhone(context) ? 6 : 25,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: Stack(
            children: [
              Padding(
                padding: padding,
                child: Material(color: Colors.transparent, child: child),
              ),
              Positioned(
                top: 0,
                left: radius,
                right: radius,
                child: IgnorePointer(
                  child: Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: dark ? .55 : .95),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xff243b57)
          : const Color(0xffedf4f9),
      borderRadius: BorderRadius.circular(20),
    ),
    child: AppText(
      text,
      style: TextStyle(
        color: (Theme.of(context).brightness == Brightness.dark
            ? canvas
            : navy),
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class Specialty extends StatelessWidget {
  const Specialty(this.title, this.subtitle, this.icon, {super.key});
  final String title, subtitle;
  final IconData icon;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 245,
    child: CardBox(
      child: Row(
        children: [
          Icon(
            icon,
            color: (Theme.of(context).brightness == Brightness.dark
                ? sky
                : orange),
            size: 24,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  title,
                  style: TextStyle(
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : navy),
                    fontWeight: FontWeight.bold,
                    fontFamily: displayFont,
                    fontFamilyFallback: const ['Roboto', 'Arial'],
                  ),
                ),
                const SizedBox(height: 4),
                AppText(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? orange
                        : Colors.black54),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
