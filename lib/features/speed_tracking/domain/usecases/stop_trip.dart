import '../repositories/speed_repository.dart';

class StopTrip {
  const StopTrip(this._repository);

  final SpeedRepository _repository;

  Future<void> call() => _repository.stopTrip();
}
