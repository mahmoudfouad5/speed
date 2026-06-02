import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../domain/entities/gps_signal_status.dart';
import '../../domain/entities/trip_metrics.dart';
import '../../domain/entities/tracking_precision.dart';
import '../../domain/repositories/speed_repository.dart';
import '../models/trip_point.dart';

class GeolocatorSpeedRepository implements SpeedRepository {
  final StreamController<TripMetrics> _controller =
      StreamController<TripMetrics>.broadcast();

  TripMetrics _metrics = const TripMetrics.initial();
  StreamSubscription<Position>? _positionSubscription;
  Timer? _ticker;
  TripPoint? _lastPoint;
  DateTime? _startedAt;
  Duration _elapsedBeforeCurrentTrip = Duration.zero;
  double _distanceMeters = 0;
  double _maxSpeedMps = 0;
  double _currentSpeedMps = 0;
  double _filteredSpeedMps = 0;
  TrackingPrecision _precision = TrackingPrecision.ultra;

  @override
  Stream<TripMetrics> watchTrip() => _controller.stream;

  @override
  Future<TripMetrics> prepare() async {
    final servicesEnabled = await Geolocator.isLocationServiceEnabled();
    if (!servicesEnabled) {
      _metrics = _metrics.copyWith(
        hasPermission: false,
        isPermissionPermanentlyDenied: false,
        signalStatus: GpsSignalStatus.disabled,
        errorMessage: 'Location services are disabled.',
      );
      _publish();
      return _metrics;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    final granted =
        permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    final permanentlyDenied = permission == LocationPermission.deniedForever;

    _metrics = _metrics.copyWith(
      hasPermission: granted,
      isPermissionPermanentlyDenied: permanentlyDenied,
      signalStatus: granted
          ? GpsSignalStatus.searching
          : GpsSignalStatus.disabled,
      errorMessage: granted
          ? null
          : permanentlyDenied
          ? 'Location permission permanently denied. Open system settings.'
          : 'Location permission denied.',
      clearError: granted,
    );
    _publish();
    return _metrics;
  }

  @override
  Future<void> startTrip() async {
    final prepared = await prepare();
    if (!prepared.hasPermission || _metrics.isTracking) {
      return;
    }

    _precision = TrackingPrecision.ultra;

    _startedAt = DateTime.now();
    _metrics = _metrics.copyWith(
      isTracking: true,
      signalStatus: GpsSignalStatus.searching,
      clearError: true,
    );
    _publish();

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 80), (_) => _tick());

    _positionSubscription?.cancel();
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: _locationSettings,
    ).listen(_onPosition, onError: _onStreamError);
  }

  @override
  Future<void> setTrackingPrecision(TrackingPrecision precision) async {
    if (_precision == precision) {
      return;
    }

    _precision = precision;

    if (_metrics.isTracking) {
      await _positionSubscription?.cancel();
      _positionSubscription = Geolocator.getPositionStream(
        locationSettings: _locationSettings,
      ).listen(_onPosition, onError: _onStreamError);
    }
  }

  @override
  Future<void> stopTrip() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    _ticker?.cancel();
    _ticker = null;

    if (_startedAt != null) {
      _elapsedBeforeCurrentTrip += DateTime.now().difference(_startedAt!);
      _startedAt = null;
    }

    _currentSpeedMps = 0;
    _lastPoint = null;
    _metrics = _rebuildMetrics(
      isTracking: false,
      currentSpeedKmh: 0,
      signalStatus: _metrics.hasPermission
          ? (_metrics.accuracyMeters == null
                ? GpsSignalStatus.searching
                : _signalFromAccuracy(_metrics.accuracyMeters!))
          : GpsSignalStatus.disabled,
    );
    _publish();
  }

  @override
  Future<void> resetTrip() async {
    final wasTracking = _metrics.isTracking;
    if (wasTracking) {
      await stopTrip();
    }

    _lastPoint = null;
    _startedAt = null;
    _elapsedBeforeCurrentTrip = Duration.zero;
    _distanceMeters = 0;
    _maxSpeedMps = 0;
    _currentSpeedMps = 0;
    _filteredSpeedMps = 0;

    _metrics = TripMetrics.initial().copyWith(
      hasPermission: _metrics.hasPermission,
      isPermissionPermanentlyDenied: _metrics.isPermissionPermanentlyDenied,
      signalStatus: _metrics.hasPermission
          ? GpsSignalStatus.searching
          : GpsSignalStatus.disabled,
      accuracyMeters: _metrics.accuracyMeters,
      errorMessage: _metrics.errorMessage,
    );
    _publish();
  }

  void _tick() {
    if (!_metrics.isTracking) {
      return;
    }
    _metrics = _rebuildMetrics();
    _publish();
  }

  void _onPosition(Position position) {
    final now = position.timestamp;
    final point = TripPoint(
      latitude: position.latitude,
      longitude: position.longitude,
      timestamp: now,
    );

    if (_lastPoint != null) {
      final segmentMeters = Geolocator.distanceBetween(
        _lastPoint!.latitude,
        _lastPoint!.longitude,
        point.latitude,
        point.longitude,
      );
      final segmentSeconds = math.max(
        0.2,
        point.timestamp.difference(_lastPoint!.timestamp).inMilliseconds / 1000,
      );
      final trustComputedSpeed =
          segmentMeters >= math.max(0.7, position.accuracy * 0.12);
      final computedSpeedMps = trustComputedSpeed
          ? segmentMeters / segmentSeconds
          : 0.0;

      if (segmentMeters >= 0.5 && position.accuracy <= 25) {
        _distanceMeters += segmentMeters;
      }

      _currentSpeedMps = _normalizeSpeed(
        rawSpeedMps: position.speed,
        computedSpeedMps: computedSpeedMps,
        accuracyMeters: position.accuracy,
        speedAccuracyMps: position.speedAccuracy,
      );
      _filteredSpeedMps = _applySpeedFilter(
        nextSpeedMps: _currentSpeedMps,
        accuracyMeters: position.accuracy,
        speedAccuracyMps: position.speedAccuracy,
      );
      _maxSpeedMps = math.max(_maxSpeedMps, _filteredSpeedMps);
    } else {
      _currentSpeedMps = math.max(0, position.speed);
      _filteredSpeedMps = _currentSpeedMps;
      _maxSpeedMps = math.max(_maxSpeedMps, _filteredSpeedMps);
    }

    _lastPoint = point;
    _metrics = _rebuildMetrics(
      signalStatus: _signalFromAccuracy(position.accuracy),
      accuracyMeters: position.accuracy,
    );
    _publish();
  }

  double _normalizeSpeed({
    required double rawSpeedMps,
    required double computedSpeedMps,
    required double accuracyMeters,
    required double speedAccuracyMps,
  }) {
    final hasRaw = rawSpeedMps.isFinite && rawSpeedMps >= 0;
    final hasComputed = computedSpeedMps.isFinite && computedSpeedMps >= 0.15;
    final hasSpeedAccuracy =
        speedAccuracyMps.isFinite &&
        speedAccuracyMps >= 0 &&
        speedAccuracyMps <= 2.5;

    if (!hasRaw && !hasComputed) {
      return 0;
    }

    double chosen;

    if (hasRaw && hasComputed) {
      final delta = (rawSpeedMps - computedSpeedMps).abs();
      if (hasSpeedAccuracy && speedAccuracyMps <= 0.6) {
        chosen = (rawSpeedMps * 0.88) + (computedSpeedMps * 0.12);
      } else if (accuracyMeters <= 8 && delta <= 1.2) {
        chosen = (rawSpeedMps * 0.8) + (computedSpeedMps * 0.2);
      } else if (accuracyMeters <= 20) {
        chosen = (rawSpeedMps * 0.65) + (computedSpeedMps * 0.35);
      } else {
        chosen = rawSpeedMps;
      }
    } else {
      chosen = hasRaw ? rawSpeedMps : computedSpeedMps;
    }

    return chosen.clamp(0, 92).toDouble();
  }

  double _applySpeedFilter({
    required double nextSpeedMps,
    required double accuracyMeters,
    required double speedAccuracyMps,
  }) {
    final hasSpeedAccuracy = speedAccuracyMps.isFinite && speedAccuracyMps >= 0;
    final smoothing = switch ((
      accuracyMeters,
      hasSpeedAccuracy ? speedAccuracyMps : 99.0,
    )) {
      (<= 6, <= 0.5) => 0.96,
      (<= 10, <= 1.0) => 0.9,
      (<= 18, <= 1.8) => 0.82,
      _ => 0.72,
    };

    if (_filteredSpeedMps <= 0.01) {
      return nextSpeedMps;
    }

    final filtered =
        (_filteredSpeedMps * (1 - smoothing)) + (nextSpeedMps * smoothing);
    return filtered.clamp(0, 92).toDouble();
  }

  LocationSettings get _iosLocationSettings {
    switch (_precision) {
      case TrackingPrecision.balanced:
        return AppleSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 2,
          activityType: ActivityType.fitness,
        );
      case TrackingPrecision.ultra:
        return AppleSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: 0,
          activityType: ActivityType.automotiveNavigation,
        );
    }
  }

  LocationSettings get _locationSettings {
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return _iosLocationSettings;
    }

    switch (_precision) {
      case TrackingPrecision.balanced:
        return AndroidSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 2,
          intervalDuration: Duration(seconds: 1),
          foregroundNotificationConfig: null,
        );
      case TrackingPrecision.ultra:
        return AndroidSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: 0,
          intervalDuration: Duration(milliseconds: 200),
          foregroundNotificationConfig: null,
        );
    }
  }

  Duration get _elapsedDuration {
    if (_startedAt == null) {
      return _elapsedBeforeCurrentTrip;
    }
    return _elapsedBeforeCurrentTrip + DateTime.now().difference(_startedAt!);
  }

  TripMetrics _rebuildMetrics({
    double? currentSpeedKmh,
    bool? isTracking,
    GpsSignalStatus? signalStatus,
    double? accuracyMeters,
  }) {
    final duration = _elapsedDuration;
    final averageSpeedKmh = duration.inSeconds <= 0
        ? 0.0
        : (_distanceMeters / duration.inSeconds) * 3.6;

    return _metrics.copyWith(
      currentSpeedKmh: currentSpeedKmh ?? _filteredSpeedMps * 3.6,
      maxSpeedKmh: _maxSpeedMps * 3.6,
      averageSpeedKmh: averageSpeedKmh,
      distanceKm: _distanceMeters / 1000,
      duration: duration,
      signalStatus: signalStatus,
      accuracyMeters: accuracyMeters,
      isTracking: isTracking,
      clearError: true,
    );
  }

  GpsSignalStatus _signalFromAccuracy(double accuracyMeters) {
    if (accuracyMeters <= 8) {
      return GpsSignalStatus.precise;
    }
    if (accuracyMeters <= 15) {
      return GpsSignalStatus.strong;
    }
    if (accuracyMeters <= 30) {
      return GpsSignalStatus.moderate;
    }
    return GpsSignalStatus.weak;
  }

  void _onStreamError(Object error) {
    _metrics = _metrics.copyWith(
      isTracking: false,
      signalStatus: GpsSignalStatus.disabled,
      errorMessage: error.toString(),
    );
    _publish();
  }

  void _publish() {
    if (!_controller.isClosed) {
      _controller.add(_metrics);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _positionSubscription?.cancel();
    _controller.close();
  }
}
