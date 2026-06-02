import 'package:flutter/material.dart';

import '../../domain/entities/gps_signal_status.dart';

class SignalChip extends StatelessWidget {
  const SignalChip({super.key, required this.status});

  final GpsSignalStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      GpsSignalStatus.disabled => const Color(0xFFF87171),
      GpsSignalStatus.searching => const Color(0xFFFBBF24),
      GpsSignalStatus.weak => const Color(0xFFFB7185),
      GpsSignalStatus.moderate => const Color(0xFF60A5FA),
      GpsSignalStatus.strong => const Color(0xFF34D399),
      GpsSignalStatus.precise => const Color(0xFF2563EB),
    };
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: color.withValues(alpha: isDark ? 0.16 : 0.1),
        border: Border.all(color: color.withValues(alpha: 0.28)),
        boxShadow: <BoxShadow>[
          BoxShadow(color: color.withValues(alpha: 0.12), blurRadius: 16),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(color: color.withValues(alpha: 0.8), blurRadius: 10),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'GPS ${status.label}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
