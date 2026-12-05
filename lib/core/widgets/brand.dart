import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class SeedlingMark extends StatelessWidget {
  const SeedlingMark({
    super.key,
    this.size = 40,
    this.markColor = AppColors.lime,
    this.background = AppColors.forest,
    this.showBackground = true,
  });

  final double size;
  final Color markColor;
  final Color background;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(size),
        painter: _SeedlingPainter(
          markColor: markColor,
          background: background,
          showBackground: showBackground,
        ),
      ),
    );
  }
}

class _SeedlingPainter extends CustomPainter {
  const _SeedlingPainter({
    required this.markColor,
    required this.background,
    required this.showBackground,
  });

  final Color markColor;
  final Color background;
  final bool showBackground;

  Path _leaf(Offset anchor, Offset tip, double bulge) {
    final direction = tip - anchor;
    final normal = Offset(-direction.dy, direction.dx);
    final controlA = anchor + direction * 0.45 + normal * bulge;
    final controlB = anchor + direction * 0.55 - normal * bulge * 0.6;
    return Path()
      ..moveTo(anchor.dx, anchor.dy)
      ..quadraticBezierTo(controlA.dx, controlA.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(controlB.dx, controlB.dy, anchor.dx, anchor.dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width * 0.24;
    if (showBackground) {
      final backgroundPaint = Paint()..color = background;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
        backgroundPaint,
      );
    }

    final width = size.width;
    final base = Offset(width * 0.5, width * 0.78);
    final stemTop = Offset(width * 0.52, width * 0.36);

    final horizon = Paint()
      ..color = markColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 0.045
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(width * 0.5, width * 0.78),
        radius: width * 0.24,
      ),
      3.34,
      2.75,
      false,
      horizon,
    );

    final stem = Paint()
      ..color = markColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 0.075
      ..strokeCap = StrokeCap.round;
    final stemPath = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(width * 0.44, width * 0.58, stemTop.dx, stemTop.dy);
    canvas.drawPath(stemPath, stem);

    final leafPaint = Paint()..color = markColor;
    canvas.drawPath(
      _leaf(
        Offset(width * 0.5, width * 0.52),
        Offset(width * 0.23, width * 0.3),
        width * 0.09,
      ),
      leafPaint,
    );
    canvas.drawPath(
      _leaf(
        Offset(width * 0.51, width * 0.44),
        Offset(width * 0.79, width * 0.2),
        width * 0.1,
      ),
      leafPaint,
    );
  }

  @override
  bool shouldRepaint(_SeedlingPainter oldDelegate) =>
      oldDelegate.markColor != markColor ||
      oldDelegate.background != background ||
      oldDelegate.showBackground != showBackground;
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size = 40,
    this.markColor = AppColors.lime,
    this.background = AppColors.forest,
    this.wordColor = AppColors.charcoal,
    this.showBackground = true,
    this.showWordmark = true,
    this.gap = AppSpace.md,
  });

  final double size;
  final Color markColor;
  final Color background;
  final Color wordColor;
  final bool showBackground;
  final bool showWordmark;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final wordmark = showWordmark
        ? Text.rich(
            TextSpan(
              style: TextStyle(
                fontFamily: 'Manrope',
                fontWeight: FontWeight.w800,
                fontSize: size * 0.55,
                letterSpacing: size * 0.045,
                color: wordColor,
              ),
              children: [
                const TextSpan(text: 'HARVEST'),
                TextSpan(
                  text: 'IQ',
                  style: TextStyle(
                    color: wordColor == AppColors.white
                        ? AppColors.lime
                        : AppColors.leaf,
                  ),
                ),
              ],
            ),
          )
        : const SizedBox.shrink();
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SeedlingMark(
            size: size,
            markColor: markColor,
            background: background,
            showBackground: showBackground,
          ),
          if (showWordmark) SizedBox(width: gap),
          if (showWordmark) wordmark,
        ],
      ),
    );
  }
}

class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.terracottaSoft,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        'Demonstration data',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.terracotta,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.color = AppColors.leaf,
    this.background = AppColors.limeSoft,
    this.icon,
  });

  final String label;
  final Color color;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
