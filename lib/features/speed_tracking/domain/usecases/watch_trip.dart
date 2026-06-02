import '../entities/trip_metrics.dart';
import '../repositories/speed_repository.dart';

class WatchTrip {
  const WatchTrip(this._repository);

  final SpeedRepository _repository;

  Stream<TripMetrics> call() => _repository.watchTrip();
}
