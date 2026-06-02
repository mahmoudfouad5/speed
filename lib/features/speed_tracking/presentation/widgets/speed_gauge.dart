import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/utils/formatters.dart';

class SpeedGauge extends StatelessWidget {
  const SpeedGauge({
    super.key,
    required this.speed,
    required this.maxDisplaySpeed,
    required this.pulse,
    this.smoothMotion = true,
  });

  final double speed;
  final double maxDisplaySpeed;
  final Animation<double> pulse;
  final bool smoothMotion;

  @override
  Widget build(BuildContext context) {
    final progress = (speed / maxDisplaySpeed).clamp(0.0, 1.0);
    final accent = Theme.of(context).colorScheme.primary;
    final unitColor = Theme.of(context).colorScheme.secondary;
    final labelColor = Theme.of(context).textTheme.labelLarge?.color;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, constraints.maxHeight);
        return Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: Duration(milliseconds: smoothMotion ? 120 : 40),
            curve: Curves.linear,
            builder: (context, animatedProgress, _) {
              return AnimatedBuilder(
                animation: pulse,
                builder: (context, child) {
                  final glowBoost = pulse.value * 20;
                  return SizedBox(
                    width: size,
                    height: size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Container(
                          width: size * 0.8,
                          height: size * 0.8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: accent.withValues(
                                  alpha: 0.16 + (pulse.value * 0.14),
                                ),
                                blurRadius: 36 + glowBoost,
                                spreadRadius: 6 + (pulse.value * 4),
                              ),
                            ],
                          ),
                        ),
                        CustomPaint(
                          size: Size.square(size),
                          painter: _GaugePainter(progress: animatedProgress),
                        ),
                        ClipOval(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                            child: Container(
                              width: size * 0.62,
                              height: size * 0.62,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: <Color>[
                                    (isDark
                                            ? const Color(0xFF132238)
                                            : Colors.white)
                                        .withValues(alpha: 0.95),
                                    (isDark
                                            ? const Color(0xFF0F172A)
                                            : const Color(0xFFEFF6FF))
                                        .withValues(alpha: 0.92),
                                  ],
                                ),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.24),
                                  width: 1.4,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    'LIVE SPEED',
                                    style: GoogleFonts.firaSans(
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color: labelColor?.withValues(
                                              alpha: 0.62,
                                            ),
                                            letterSpacing: 3.2,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  SizedBox(height: size * 0.035),
                                  TweenAnimationBuilder<double>(
                                    tween: Tween<double>(end: speed),
                                    duration: Duration(
                                      milliseconds: smoothMotion ? 90 : 30,
                                    ),
                                    curve: Curves.linear,
                                    builder: (context, value, _) {
                                      return Text(
                                        Formatters.speed(value),
                                        style: GoogleFonts.firaCode(
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .displayLarge
                                              ?.copyWith(
                                                fontSize: size * 0.28,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: -7,
                                                height: 0.82,
                                              ),
                                        ),
                                      );
                                    },
                                  ),
                                  SizedBox(height: size * 0.018),
                                  Text(
                                    'km/h',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          fontSize: size * 0.055,
                                          color: unitColor,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.8,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ).animate().fadeIn(duration: 500.ms),
        );
      },
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({required this.progress});

  final double progress;

  static const double _startAngle = math.pi * 0.75;
  static const double _sweep = math.pi * 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final trackRect = Rect.fromCircle(center: center, radius: radius * 0.44);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = radius * 0.075
      ..shader = SweepGradient(
        startAngle: _startAngle,
        endAngle: _startAngle + _sweep,
        colors: const <Color>[
          Color(0x1CFFFFFF),
          Color(0x0F3B82F6),
          Color(0x122563EB),
        ],
      ).createShader(trackRect);

    final activePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = radius * 0.12
      ..shader = SweepGradient(
        startAngle: _startAngle,
        endAngle: _startAngle + _sweep,
        colors: const <Color>[
          Color(0xFFFDE68A),
          Color(0xFF2563EB),
          Color(0xFF3B82F6),
          Color(0xFFF97316),
        ],
      ).createShader(trackRect)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);

    canvas.drawArc(trackRect, _startAngle, _sweep, false, trackPaint);
    canvas.drawArc(
      trackRect,
      _startAngle,
      _sweep * progress,
      false,
      activePaint,
    );

    final needleAngle = _startAngle + (_sweep * progress);
    final needleInner = Offset(
      center.dx + math.cos(needleAngle) * radius * 0.1,
      center.dy + math.sin(needleAngle) * radius * 0.1,
    );
    final needleOuter = Offset(
      center.dx + math.cos(needleAngle) * radius * 0.46,
      center.dy + math.sin(needleAngle) * radius * 0.46,
    );
    final needlePaint = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[Color(0xFFFDE68A), Color(0xFFF97316)],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeWidth = radius * 0.022
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawLine(needleInner, needleOuter, needlePaint);

    for (var i = 0; i <= 12; i++) {
      final tickProgress = i / 12;
      final angle = _startAngle + (_sweep * tickProgress);
      final outer = Offset(
        center.dx + math.cos(angle) * radius * 0.49,
        center.dy + math.sin(angle) * radius * 0.49,
      );
      final inner = Offset(
        center.dx + math.cos(angle) * radius * 0.39,
        center.dy + math.sin(angle) * radius * 0.39,
      );
      final tickPaint = Paint()
        ..color = Colors.white.withValues(
          alpha: tickProgress <= progress ? 0.9 : 0.16,
        )
        ..strokeWidth = radius * 0.013
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(inner, outer, tickPaint);
    }

    final centerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.014
      ..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawCircle(center, radius * 0.31, centerRing);

    final hubPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const RadialGradient(
        colors: <Color>[Color(0xFFFDE68A), Color(0xFFF97316)],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.08));
    canvas.drawCircle(center, radius * 0.045, hubPaint);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
