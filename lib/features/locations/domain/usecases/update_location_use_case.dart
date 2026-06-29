import '../../../../core/errors/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/location.dart';
import '../repositories/location_repository.dart';

class UpdateLocationUseCase {
  final LocationRepository repository;

  UpdateLocationUseCase(this.repository);

  Future<Either<Failure, Location>> call({
    required String id,
    required String name,
    required double latitude,
    required double longitude,
    required double radiusM,
    required bool isActive,
  }) {
    return repository.updateLocation(
      id: id,
      name: name,
      latitude: latitude,
      longitude: longitude,
      radiusM: radiusM,
      isActive: isActive,
    );
  }
}
