import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/geolocator_speed_repository.dart';
import '../../domain/entities/trip_metrics.dart';
import '../../domain/entities/tracking_precision.dart';
import '../../domain/repositories/speed_repository.dart';
import '../../domain/usecases/prepare_trip.dart';
import '../../domain/usecases/reset_trip.dart';
import '../../domain/usecases/start_trip.dart';
import '../../domain/usecases/stop_trip.dart';
import '../../domain/usecases/watch_trip.dart';

final speedRepositoryProvider = Provider<SpeedRepository>((ref) {
  final repository = GeolocatorSpeedRepository();
  ref.onDispose(repository.dispose);
  return repository;
});

final tripControllerProvider = NotifierProvider<TripController, TripMetrics>(
  TripController.new,
);

class TripController extends Notifier<TripMetrics> {
  StreamSubscription<TripMetrics>? _subscription;

  late final PrepareTrip _prepareTrip = PrepareTrip(
    ref.read(speedRepositoryProvider),
  );
  late final StartTrip _startTrip = StartTrip(
    ref.read(speedRepositoryProvider),
  );
  late final StopTrip _stopTrip = StopTrip(ref.read(speedRepositoryProvider));
  late final ResetTrip _resetTrip = ResetTrip(
    ref.read(speedRepositoryProvider),
  );
  late final WatchTrip _watchTrip = WatchTrip(
    ref.read(speedRepositoryProvider),
  );

  @override
  TripMetrics build() {
    final initialState = const TripMetrics.initial();
    _subscription = _watchTrip().listen((metrics) => state = metrics);
    ref.onDispose(() => _subscription?.cancel());
    unawaited(initialize());
    return initialState;
  }

  Future<void> initialize() async {
    state = await _prepareTrip();
  }

  Future<void> setPrecision(TrackingPrecision precision) {
    return ref.read(speedRepositoryProvider).setTrackingPrecision(precision);
  }

  Future<void> startTrip() => _startTrip();

  Future<void> stopTrip() => _stopTrip();

  Future<void> resetTrip() => _resetTrip();
}
