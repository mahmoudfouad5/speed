import '../repositories/speed_repository.dart';

class ResetTrip {
  const ResetTrip(this._repository);

  final SpeedRepository _repository;

  Future<void> call() => _repository.resetTrip();
}
