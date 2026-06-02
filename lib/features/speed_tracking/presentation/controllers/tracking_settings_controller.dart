import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/tracking_precision.dart';

final trackingSettingsProvider =
    NotifierProvider<TrackingSettingsController, TrackingSettings>(
      TrackingSettingsController.new,
    );

class TrackingSettings {
  const TrackingSettings({
    required this.precision,
    required this.autoStart,
    required this.smartSmoothing,
  });

  const TrackingSettings.initial()
    : precision = TrackingPrecision.ultra,
      autoStart = true,
      smartSmoothing = true;

  final TrackingPrecision precision;
  final bool autoStart;
  final bool smartSmoothing;

  TrackingSettings copyWith({
    TrackingPrecision? precision,
    bool? autoStart,
    bool? smartSmoothing,
  }) {
    return TrackingSettings(
      precision: precision ?? this.precision,
      autoStart: autoStart ?? this.autoStart,
      smartSmoothing: smartSmoothing ?? this.smartSmoothing,
    );
  }
}

class TrackingSettingsController extends Notifier<TrackingSettings> {
  @override
  TrackingSettings build() => const TrackingSettings.initial();

  void setPrecision(TrackingPrecision precision) {
    state = state.copyWith(precision: precision);
  }

  void setAutoStart(bool autoStart) {
    state = state.copyWith(autoStart: autoStart);
  }

  void setSmartSmoothing(bool smartSmoothing) {
    state = state.copyWith(smartSmoothing: smartSmoothing);
  }
}
