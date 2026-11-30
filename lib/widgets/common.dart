import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';

/// Elevated paper card with a hairline border and a soft green-tinted shadow.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = AppColors.card,
    this.borderColor = AppColors.line,
    this.radius = 22,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: r,
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.forest.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: r,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Small rounded label.
class Pill extends StatelessWidget {
  const Pill(
    this.label, {
    super.key,
    this.icon,
    this.background = AppColors.sage,
    this.foreground = AppColors.forest,
    this.dense = false,
  });

  final String label;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 9 : 12, vertical: dense ? 4 : 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 12 : 14, color: foreground),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: sans(
              dense ? 11 : 12.5,
              weight: FontWeight.w700,
              color: foreground,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Outlined, quieter tag (amenities and the like).
class Tag extends StatelessWidget {
  const Tag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(label, style: sans(11.5, color: AppColors.muted, weight: FontWeight.w700)),
    );
  }
}

/// Booking status chip with a per-status colour.
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key, this.dense = true});

  final String status;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case kConfirmed:
        return Pill(
          status,
          icon: Icons.check_circle_rounded,
          background: const Color(0xFFD7EBDD),
          foreground: AppColors.leaf,
          dense: dense,
        );
      case kCompleted:
        return Pill(
          status,
          icon: Icons.verified_rounded,
          background: AppColors.forest,
          foreground: AppColors.paper,
          dense: dense,
        );
      default:
        return Pill(
          status,
          icon: Icons.schedule_rounded,
          background: AppColors.goldSoft,
          foreground: AppColors.goldDeep,
          dense: dense,
        );
    }
  }
}

/// Selectable pill used for filters, categories and quick amounts.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.forest : AppColors.card,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? AppColors.forest : AppColors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: selected ? AppColors.goldSoft : AppColors.muted),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: sans(
                  13.5,
                  weight: FontWeight.w700,
                  color: selected ? AppColors.paper : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular outlined icon button for headers.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.card,
        shape: const CircleBorder(side: BorderSide(color: AppColors.line)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Icon(icon, size: 20, color: AppColors.forest),
          ),
        ),
      ),
    );
  }
}

/// Serif section title with an optional trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: Text(title, style: serif(23))),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Large editorial heading used at the top of the tab screens.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: sans(11.5, weight: FontWeight.w900, color: AppColors.goldDeep, letterSpacing: 1.8),
          ),
          const SizedBox(height: 6),
          Text(title, style: serif(36, height: 1.05)),
          const SizedBox(height: 8),
          Text(subtitle, style: sans(14, color: AppColors.muted, height: 1.4)),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: AppColors.sage, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.leaf, size: 30),
          ),
          const SizedBox(height: 16),
          Text(title, style: serif(22), textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            message,
            style: sans(13.5, color: AppColors.muted, height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Capacity / progress bar that animates to its value.
class CapacityBar extends StatelessWidget {
  const CapacityBar({super.key, required this.value, this.color = AppColors.leaf, this.height = 8});

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0).toDouble();
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: AppColors.sage)),
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: target),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, v, child) {
                  return FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: v,
                    child: ColoredBox(color: color),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Number that counts up to its value.
class CountUp extends StatelessWidget {
  const CountUp({super.key, required this.value, required this.style});

  final int value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Text(groupDigits(v.round()), style: style),
    );
  }
}

/// Fade + rise entrance. Later [index] values take slightly longer, which
/// reads as a gentle stagger when several are used in a column.
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + index * 110),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, (1 - t) * 18), child: child),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Brand: grain texture + logo mark
// ---------------------------------------------------------------------------

/// Tiled, slightly rotated rice grains. Used at low opacity as a texture.
class GrainPainter extends CustomPainter {
  const GrainPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const stepX = 36.0;
    const stepY = 30.0;
    final rows = (size.height / stepY).ceil() + 1;
    final cols = (size.width / stepX).ceil() + 1;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final x = c * stepX + (r.isOdd ? stepX / 2 : 0.0);
        final y = r * stepY;
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(-0.62 + ((r * 7 + c * 3) % 5) * 0.07);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 10, height: 4.4), paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(GrainPainter oldDelegate) => oldDelegate.color != color;
}

/// Fill a [Stack] with the grain texture.
class GrainLayer extends StatelessWidget {
  const GrainLayer({super.key, this.color = const Color(0x12FFFFFF)});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(child: CustomPaint(painter: GrainPainter(color))),
    );
  }
}

/// Shield (secure) holding a grain of rice.
class LogoMark extends StatelessWidget {
  const LogoMark({
    super.key,
    this.size = 40,
    this.shield = AppColors.goldSoft,
    this.grain = AppColors.forest,
  });

  final double size;
  final Color shield;
  final Color grain;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter(shield, grain)),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.shield, this.grain);

  final Color shield;
  final Color grain;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.5, h * 0.03)
      ..lineTo(w * 0.92, h * 0.17)
      ..lineTo(w * 0.92, h * 0.5)
      ..quadraticBezierTo(w * 0.92, h * 0.82, w * 0.5, h * 0.97)
      ..quadraticBezierTo(w * 0.08, h * 0.82, w * 0.08, h * 0.5)
      ..lineTo(w * 0.08, h * 0.17)
      ..close();
    canvas.drawPath(path, Paint()..color = shield);

    // Main grain
    canvas.save();
    canvas.translate(w * 0.5, h * 0.5);
    canvas.rotate(-0.55);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.26, height: h * 0.52),
      Paint()..color = grain,
    );
    canvas.drawLine(
      Offset(0, -h * 0.2),
      Offset(0, h * 0.2),
      Paint()
        ..color = shield
        ..strokeWidth = w * 0.025
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    // Small companion grain
    canvas.save();
    canvas.translate(w * 0.69, h * 0.66);
    canvas.rotate(0.7);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.13, height: h * 0.26),
      Paint()..color = grain.withValues(alpha: 0.55),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) {
    return oldDelegate.shield != shield || oldDelegate.grain != grain;
  }
}

// ---------------------------------------------------------------------------
// Pass visuals
// ---------------------------------------------------------------------------

/// Deterministic QR-style pattern for the prototype pass. It is a visual
/// placeholder and is NOT scannable.
class QrPainter extends CustomPainter {
  const QrPainter(this.seed, {this.color = AppColors.forest});

  final String seed;
  final Color color;

  static const int _n = 25;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _n;
    final paint = Paint()..color = color;

    // Small modulus keeps the arithmetic identical on web and native.
    var state = 7;
    for (final u in seed.codeUnits) {
      state = (state * 31 + u) % 65537;
    }

    bool finderOn(int r, int c) {
      return r == 0 || r == 6 || c == 0 || c == 6 || (r >= 2 && r <= 4 && c >= 2 && c <= 4);
    }

    for (var r = 0; r < _n; r++) {
      for (var c = 0; c < _n; c++) {
        final inFinder = (r < 8 && c < 8) || (r < 8 && c >= _n - 8) || (r >= _n - 8 && c < 8);
        bool filled;
        if (inFinder) {
          final lr = r < 8 ? r : r - (_n - 8);
          final lc = c < 8 ? c : c - (_n - 8);
          filled = lr < 7 && lc < 7 && finderOn(lr, lc);
        } else {
          state = (state * 75 + 74) % 65537;
          filled = ((state >> 3) % 100) < 47;
        }
        if (filled) {
          canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell + 0.3, cell + 0.3), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(QrPainter oldDelegate) => oldDelegate.seed != seed || oldDelegate.color != color;
}

/// Perforation line between the two halves of the pass.
class DashedDivider extends StatelessWidget {
  const DashedDivider({super.key, this.color = AppColors.line});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(painter: _DashPainter(color)),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0.5), Offset(x + 6, 0.5), paint);
      x += 11;
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => oldDelegate.color != color;
}
