import '../../../../core/errors/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/location.dart';
import '../repositories/location_repository.dart';

class AddLocationUseCase {
  final LocationRepository repository;

  AddLocationUseCase(this.repository);

  Future<Either<Failure, Location>> call({
    required String name,
    required double latitude,
    required double longitude,
    required double radiusM,
  }) {
    return repository.addLocation(
      name: name,
      latitude: latitude,
      longitude: longitude,
      radiusM: radiusM,
    );
  }
}
