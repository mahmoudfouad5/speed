import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/gps_signal_status.dart';
import '../../domain/entities/tracking_precision.dart';
import '../controllers/trip_controller.dart';
import '../widgets/glass_panel.dart';
import '../widgets/signal_chip.dart';
import '../widgets/speed_gauge.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  double _previousSpeed = 0;
  bool _didBootstrap = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_didBootstrap || !mounted) {
        return;
      }

      _didBootstrap = true;
      await ref
          .read(tripControllerProvider.notifier)
          .setPrecision(TrackingPrecision.ultra);
      await ref.read(tripControllerProvider.notifier).startTrip();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(tripControllerProvider, (_, next) {
      if (next.currentSpeedKmh > _previousSpeed + 0.4) {
        _pulseController
          ..reset()
          ..forward();
      }
      _previousSpeed = next.currentSpeedKmh;
    });

    final metrics = ref.watch(tripControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const <Color>[
                    Color(0xFF030303),
                    Color(0xFF090909),
                    Color(0xFF111827),
                  ]
                : const <Color>[
                    Color(0xFFF9FAFB),
                    Color(0xFFF3F4F6),
                    Color(0xFFE5E7EB),
                  ],
          ),
        ),
        child: Stack(
          children: <Widget>[
            _Backdrop(isDark: isDark),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                child: Column(
                  children: <Widget>[
                    _Header(
                      signalStatus: metrics.signalStatus,
                      onRestart: () async {
                        await ref
                            .read(tripControllerProvider.notifier)
                            .resetTrip();
                        await ref
                            .read(tripControllerProvider.notifier)
                            .setPrecision(TrackingPrecision.ultra);
                        await ref
                            .read(tripControllerProvider.notifier)
                            .startTrip();
                      },
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 760),
                          child: GlassPanel(
                            radius: 36,
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                            child: Column(
                              children: <Widget>[
                                Text(
                                  'LIVE SPEED',
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.secondary,
                                        letterSpacing: 4,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ).animate().fadeIn(duration: 300.ms),
                                const SizedBox(height: 10),
                                Expanded(
                                  child: SpeedGauge(
                                    speed: metrics.currentSpeedKmh,
                                    maxDisplaySpeed: 280,
                                    pulse: _pulseController,
                                    smoothMotion: false,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                _TelemetryBar(
                                  signalStatus: metrics.signalStatus,
                                  accuracyMeters: metrics.accuracyMeters,
                                  errorMessage: metrics.errorMessage,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      metrics.errorMessage ??
                          (metrics.accuracyMeters == null
                              ? 'Offline mode is ready. Waiting for a strong GPS lock.'
                              : 'Offline GPS active • ${Formatters.speed(metrics.currentSpeedKmh)} km/h live'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.74),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.signalStatus, required this.onRestart});

  final GpsSignalStatus signalStatus;
  final Future<void> Function() onRestart;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Velocity One',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Car-style live speedometer',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SignalChip(status: signalStatus),
        const SizedBox(width: 10),
        IconButton.filledTonal(
          onPressed: onRestart,
          icon: const Icon(Icons.gps_fixed_rounded),
          style: IconButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.secondary,
            backgroundColor: Theme.of(
              context,
            ).colorScheme.secondary.withValues(alpha: 0.12),
            padding: const EdgeInsets.all(16),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 350.ms).moveY(begin: -8, end: 0);
  }
}

class _TelemetryBar extends StatelessWidget {
  const _TelemetryBar({
    required this.signalStatus,
    required this.accuracyMeters,
    required this.errorMessage,
  });

  final GpsSignalStatus signalStatus;
  final double? accuracyMeters;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.secondary;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        _TelemetryPill(
          icon: Icons.satellite_alt_rounded,
          label: 'GPS',
          value: signalStatus.label,
          accent: Theme.of(context).colorScheme.primary,
        ),
        _TelemetryPill(
          icon: Icons.my_location_rounded,
          label: 'ACCURACY',
          value: accuracyMeters == null
              ? 'Scanning'
              : '${accuracyMeters!.toStringAsFixed(0)} m',
          accent: accent,
        ),
        _TelemetryPill(
          icon: errorMessage == null
              ? Icons.flash_on_rounded
              : Icons.warning_amber_rounded,
          label: 'MODE',
          value: errorMessage == null ? 'Offline GPS' : 'Check GPS',
          accent: errorMessage == null
              ? const Color(0xFF22C55E)
              : const Color(0xFFEF4444),
        ),
      ],
    );
  }
}

class _TelemetryPill extends StatelessWidget {
  const _TelemetryPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: accent.withValues(alpha: 0.12),
        border: Border.all(color: accent.withValues(alpha: 0.26)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 18, color: accent),
          const SizedBox(width: 10),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.2,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.58),
                ),
              ),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -120,
            left: -40,
            child: _GlowOrb(
              size: 260,
              colors: isDark
                  ? const <Color>[Color(0x55F97316), Color(0x00F97316)]
                  : const <Color>[Color(0x33F97316), Color(0x00F97316)],
            ),
          ),
          Positioned(
            bottom: -150,
            right: -10,
            child: _GlowOrb(
              size: 320,
              colors: isDark
                  ? const <Color>[Color(0x442563EB), Color(0x002563EB)]
                  : const <Color>[Color(0x332563EB), Color(0x002563EB)],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.colors});

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: colors),
      ),
    );
  }
}
