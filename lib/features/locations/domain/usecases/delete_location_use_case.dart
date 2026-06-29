import '../../../../core/errors/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/location_repository.dart';

class DeleteLocationUseCase {
  final LocationRepository repository;

  DeleteLocationUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) {
    return repository.deleteLocation(id);
  }
}
