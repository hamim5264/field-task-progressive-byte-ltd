import '../../../../core/database/local_storage.dart';
import '../../../../core/errors/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final LocalStorage localStorage;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localStorage,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(
          NetworkFailure('No internet connection. Cannot log in.'),
        );
      }

      final payload = await remoteDataSource.login(
        email: email,
        password: password,
      );

      final accessToken =
          payload['access_token'] ?? payload['accessToken'] ?? '';
      final refreshToken =
          payload['refresh_token'] ?? payload['refreshToken'] ?? '';

      if (accessToken.isNotEmpty) {
        await localStorage.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );
      }

      final userModel = UserModel.fromJson(payload);
      await localStorage.saveUserProfile(userModel.toJson());

      return Right(userModel);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(
          NetworkFailure('No internet connection. Cannot register.'),
        );
      }

      final userModel = await remoteDataSource.register(
        email: email,
        password: password,
        fullName: fullName,
      );
      return Right(userModel);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
    } catch (_) {}

    await localStorage.clearTokens();
    await localStorage.clearUserProfile();
    await localStorage.clearSyncQueue();
    await localStorage.clearTodosCache();
    await localStorage.clearLocationsCache();

    return const Right(null);
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      if (await networkInfo.isConnected) {
        final userModel = await remoteDataSource.getCurrentUser();
        await localStorage.saveUserProfile(userModel.toJson());
        return Right(userModel);
      } else {
        final userJson = localStorage.getUserProfile();
        if (userJson != null) {
          return Right(UserModel.fromJson(userJson));
        }
        return const Left(
          CacheFailure('No cached profile found and device is offline.'),
        );
      }
    } catch (e) {
      final userJson = localStorage.getUserProfile();
      if (userJson != null) {
        return Right(UserModel.fromJson(userJson));
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await localStorage.getAccessToken();
    return token != null;
  }
}
