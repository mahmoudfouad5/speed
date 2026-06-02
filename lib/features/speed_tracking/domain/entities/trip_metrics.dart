import 'gps_signal_status.dart';

class TripMetrics {
  const TripMetrics({
    required this.currentSpeedKmh,
    required this.maxSpeedKmh,
    required this.averageSpeedKmh,
    required this.distanceKm,
    required this.duration,
    required this.signalStatus,
    required this.accuracyMeters,
    required this.isTracking,
    required this.hasPermission,
    required this.isPermissionPermanentlyDenied,
    this.errorMessage,
  });

  const TripMetrics.initial()
    : currentSpeedKmh = 0,
      maxSpeedKmh = 0,
      averageSpeedKmh = 0,
      distanceKm = 0,
      duration = Duration.zero,
      signalStatus = GpsSignalStatus.searching,
      accuracyMeters = null,
      isTracking = false,
      hasPermission = false,
      isPermissionPermanentlyDenied = false,
      errorMessage = null;

  final double currentSpeedKmh;
  final double maxSpeedKmh;
  final double averageSpeedKmh;
  final double distanceKm;
  final Duration duration;
  final GpsSignalStatus signalStatus;
  final double? accuracyMeters;
  final bool isTracking;
  final bool hasPermission;
  final bool isPermissionPermanentlyDenied;
  final String? errorMessage;

  TripMetrics copyWith({
    double? currentSpeedKmh,
    double? maxSpeedKmh,
    double? averageSpeedKmh,
    double? distanceKm,
    Duration? duration,
    GpsSignalStatus? signalStatus,
    double? accuracyMeters,
    bool clearAccuracy = false,
    bool? isTracking,
    bool? hasPermission,
    bool? isPermissionPermanentlyDenied,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TripMetrics(
      currentSpeedKmh: currentSpeedKmh ?? this.currentSpeedKmh,
      maxSpeedKmh: maxSpeedKmh ?? this.maxSpeedKmh,
      averageSpeedKmh: averageSpeedKmh ?? this.averageSpeedKmh,
      distanceKm: distanceKm ?? this.distanceKm,
      duration: duration ?? this.duration,
      signalStatus: signalStatus ?? this.signalStatus,
      accuracyMeters: clearAccuracy
          ? null
          : accuracyMeters ?? this.accuracyMeters,
      isTracking: isTracking ?? this.isTracking,
      hasPermission: hasPermission ?? this.hasPermission,
      isPermissionPermanentlyDenied:
          isPermissionPermanentlyDenied ?? this.isPermissionPermanentlyDenied,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
