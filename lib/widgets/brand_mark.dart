// brand_mark.dart
// The TechZone logo mark: a rounded tile with the bolt glyph, optionally
// followed by the wordmark.

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 44,
    this.showWordmark = true,
    this.subtitle,
  });

  final double size;
  final bool showWordmark;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accent,
            Color.lerp(AppColors.accent, AppColors.secondary, 0.55)!,
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(
        Icons.bolt_rounded,
        size: size * 0.58,
        color: AppColors.onAccent,
      ),
    );

    if (!showWordmark) return mark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'TechZone',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: size * 0.45,
                letterSpacing: -0.6,
              ),
            ),
            if (subtitle != null)
              Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}
