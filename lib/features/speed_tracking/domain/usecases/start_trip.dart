import '../repositories/speed_repository.dart';

class StartTrip {
  const StartTrip(this._repository);

  final SpeedRepository _repository;

  Future<void> call() => _repository.startTrip();
}
