import '../entities/trip_metrics.dart';
import '../repositories/speed_repository.dart';

class PrepareTrip {
  const PrepareTrip(this._repository);

  final SpeedRepository _repository;

  Future<TripMetrics> call() => _repository.prepare();
}
