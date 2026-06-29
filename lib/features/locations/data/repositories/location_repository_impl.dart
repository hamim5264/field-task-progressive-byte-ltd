import '../../../../core/database/local_storage.dart';
import '../../../../core/errors/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/location.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_remote_data_source.dart';
import '../models/location_model.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationRemoteDataSource remoteDataSource;
  final LocalStorage localStorage;
  final NetworkInfo networkInfo;

  LocationRepositoryImpl({
    required this.remoteDataSource,
    required this.localStorage,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Location>>> getLocations() async {
    try {
      if (await networkInfo.isConnected) {
        final remoteModels = await remoteDataSource.getLocations();
        // Update local cache
        final jsonList = remoteModels.map((m) => m.toJson()).toList();
        await localStorage.cacheLocations(jsonList);
        return Right(remoteModels);
      } else {
        // Retrieve from cache
        final cachedJson = localStorage.getCachedLocations();
        final cachedList = cachedJson.map((json) => LocationModel.fromJson(Map<String, dynamic>.from(json))).toList();
        return Right(cachedList);
      }
    } catch (e) {
      // Fallback to cache on error
      final cachedJson = localStorage.getCachedLocations();
      if (cachedJson.isNotEmpty) {
        final cachedList = cachedJson.map((json) => LocationModel.fromJson(Map<String, dynamic>.from(json))).toList();
        return Right(cachedList);
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Location>> addLocation({
    required String name,
    required double latitude,
    required double longitude,
    required double radiusM,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('No internet connection. Cannot add location.'));
      }
      
      final remoteModel = await remoteDataSource.addLocation(
        name: name,
        latitude: latitude,
        longitude: longitude,
        radiusM: radiusM,
      );

      // Refresh cache
      await _syncCacheWithRemote();
      return Right(remoteModel);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Location>> updateLocation({
    required String id,
    required String name,
    required double latitude,
    required double longitude,
    required double radiusM,
    required bool isActive,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('No internet connection. Cannot update location.'));
      }

      final remoteModel = await remoteDataSource.updateLocation(
        id: id,
        name: name,
        latitude: latitude,
        longitude: longitude,
        radiusM: radiusM,
        isActive: isActive,
      );

      // Refresh cache
      await _syncCacheWithRemote();
      return Right(remoteModel);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteLocation(String id) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('No internet connection. Cannot delete location.'));
      }

      await remoteDataSource.deleteLocation(id);
      
      // Refresh cache
      await _syncCacheWithRemote();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<void> _syncCacheWithRemote() async {
    try {
      final remoteModels = await remoteDataSource.getLocations();
      final jsonList = remoteModels.map((m) => m.toJson()).toList();
      await localStorage.cacheLocations(jsonList);
    } catch (_) {}
  }
}
