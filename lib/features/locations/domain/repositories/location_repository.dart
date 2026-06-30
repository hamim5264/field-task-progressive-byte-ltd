import '../../../../core/errors/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/location.dart';

abstract class LocationRepository {
  Future<Either<Failure, List<Location>>> getLocations();

  Future<Either<Failure, Location>> addLocation({
    required String name,
    required double latitude,
    required double longitude,
    required double radiusM,
  });

  Future<Either<Failure, Location>> updateLocation({
    required String id,
    required String name,
    required double latitude,
    required double longitude,
    required double radiusM,
    required bool isActive,
  });

  Future<Either<Failure, void>> deleteLocation(String id);
}
