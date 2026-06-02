import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ActionBar extends StatelessWidget {
  const ActionBar({
    super.key,
    required this.isTracking,
    required this.onStart,
    required this.onStop,
    required this.onReset,
  });

  final bool isTracking;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colorScheme.surface.withValues(alpha: 0.74),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 420;

              if (isCompact) {
                return Column(
                  children: <Widget>[
                    SizedBox(
                      width: double.infinity,
                      child: _ActionButton(
                        label: isTracking ? 'Tracking Live' : 'Start Trip',
                        icon: isTracking
                            ? Icons.motion_photos_on_rounded
                            : Icons.play_arrow_rounded,
                        accent: colorScheme.primary,
                        onTap: isTracking ? null : onStart,
                        filled: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _ActionButton(
                            label: 'Stop Trip',
                            icon: Icons.pause_rounded,
                            accent: const Color(0xFFEF4444),
                            onTap: isTracking ? onStop : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ActionButton(
                            label: 'Reset',
                            icon: Icons.restart_alt_rounded,
                            accent: colorScheme.secondary,
                            onTap: onReset,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(
                    child: _ActionButton(
                      label: isTracking ? 'Tracking Live' : 'Start Trip',
                      icon: isTracking
                          ? Icons.motion_photos_on_rounded
                          : Icons.play_arrow_rounded,
                      accent: colorScheme.primary,
                      onTap: isTracking ? null : onStart,
                      filled: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionButton(
                      label: 'Stop Trip',
                      icon: Icons.pause_rounded,
                      accent: const Color(0xFFEF4444),
                      onTap: isTracking ? onStop : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionButton(
                      label: 'Reset',
                      icon: Icons.restart_alt_rounded,
                      accent: colorScheme.secondary,
                      onTap: onReset,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ).animate().fadeIn(duration: 450.ms).moveY(begin: 18, end: 0);
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = filled ? Colors.white : colorScheme.onSurface;

    return AnimatedScale(
      scale: disabled ? 0.98 : 1,
      duration: const Duration(milliseconds: 180),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: filled
                  ? LinearGradient(
                      colors: <Color>[
                        accent.withValues(alpha: disabled ? 0.6 : 0.95),
                        accent.withValues(alpha: disabled ? 0.45 : 0.8),
                      ],
                    )
                  : null,
              color: filled
                  ? null
                  : colorScheme.surfaceContainerHighest.withValues(
                      alpha: disabled ? 0.35 : 0.75,
                    ),
              border: Border.all(
                color: accent.withValues(alpha: disabled ? 0.18 : 0.36),
              ),
              boxShadow: disabled
                  ? null
                  : <BoxShadow>[
                      BoxShadow(
                        color: accent.withValues(alpha: 0.12),
                        blurRadius: 14,
                      ),
                    ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, color: filled ? Colors.white : accent, size: 22),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: disabled
                          ? foreground.withValues(alpha: 0.4)
                          : foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
