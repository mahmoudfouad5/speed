import '../entities/trip_metrics.dart';
import '../entities/tracking_precision.dart';

abstract class SpeedRepository {
  Stream<TripMetrics> watchTrip();

  Future<TripMetrics> prepare();

  Future<void> startTrip();

  Future<void> stopTrip();

  Future<void> resetTrip();

  Future<void> setTrackingPrecision(TrackingPrecision precision);

  void dispose();
}
