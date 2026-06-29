import '../../../../core/errors/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/location.dart';
import '../repositories/location_repository.dart';

class GetLocationsUseCase {
  final LocationRepository repository;

  GetLocationsUseCase(this.repository);

  Future<Either<Failure, List<Location>>> call() {
    return repository.getLocations();
  }
}
