import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/auth/data/datasources/auth_service.dart';
import 'package:interview_ai/features/auth/domain/entities/user_entity.dart';
import 'package:interview_ai/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthService _authService;

  AuthRepositoryImpl(this._authService);

  @override
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final user = await _authService.signInWithEmailAndPassword(email, password);
      return Right(user);
    } catch (e) {
      return Left(AuthFailure('Failed to sign in: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithEmailAndPassword(
    String email,
    String password,
    String name,
  ) async {
    try {
      final user = await _authService.signUpWithEmailAndPassword(email, password, name);
      return Right(user);
    } catch (e) {
      return Left(AuthFailure('Failed to sign up: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithEmailAndPasswordAndPhoto(
    String email,
    String password,
    String name,
    String? photoPath,
  ) async {
    try {
      final user = await _authService.signUpWithEmailAndPasswordAndPhoto(email, password, name, photoPath);
      return Right(user);
    } catch (e) {
      return Left(AuthFailure('Failed to sign up: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _authService.signOut();
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure('Failed to sign out: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final user = await _authService.getCurrentUser();
      return Right(user);
    } catch (e) {
      return Left(AuthFailure('Failed to get current user: ${e.toString()}'));
    }
  }

  @override
  Stream<UserEntity?> authStateChanges() {
    return _authService.authStateChanges();
  }
}
