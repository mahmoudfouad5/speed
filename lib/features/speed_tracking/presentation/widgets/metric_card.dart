import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'glass_panel.dart';

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
    this.lottieAsset,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final String? lottieAsset;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxHeight <= 156;
        final padding = isCompact ? 14.0 : 18.0;
        final iconSize = isCompact ? 38.0 : 44.0;
        final iconRadius = isCompact ? 14.0 : 18.0;
        final titleStyle =
            (Theme.of(context).textTheme.titleMedium ?? const TextStyle())
                .copyWith(
                  color: onSurface.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w600,
                  fontSize: isCompact ? 15 : null,
                  height: isCompact ? 1.25 : null,
                );
        final valueStyle =
            (Theme.of(context).textTheme.headlineSmall ?? const TextStyle())
                .copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                  fontSize: isCompact ? 22 : null,
                  height: isCompact ? 1.0 : 1.1,
                );
        final subtitleStyle =
            (Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
                .copyWith(
                  color: onSurface.withValues(alpha: 0.58),
                  fontSize: isCompact ? 12.5 : null,
                  height: isCompact ? 1.15 : 1.25,
                );

        return GlassPanel(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: iconSize,
                    height: iconSize,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(iconRadius),
                      gradient: LinearGradient(
                        colors: <Color>[
                          accent.withValues(alpha: 0.28),
                          accent.withValues(alpha: 0.08),
                        ],
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: accent.withValues(alpha: 0.16),
                          blurRadius: isCompact ? 14 : 18,
                        ),
                      ],
                    ),
                    child: Icon(icon, color: accent, size: isCompact ? 20 : 24),
                  ),
                  const Spacer(),
                  if (lottieAsset != null)
                    SizedBox(
                      width: isCompact ? 34 : 40,
                      height: isCompact ? 34 : 40,
                      child: Lottie.asset(
                        lottieAsset!,
                        repeat: true,
                        fit: BoxFit.contain,
                      ),
                    ),
                ],
              ),
              SizedBox(height: isCompact ? 10 : 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle,
                    ),
                    SizedBox(height: isCompact ? 6 : 8),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: valueStyle,
                    ),
                    SizedBox(height: isCompact ? 4 : 6),
                    Text(
                      subtitle,
                      maxLines: isCompact ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: subtitleStyle,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
