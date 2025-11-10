import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  /// Sign in with email and password
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword(
    String email,
    String password,
  );

  /// Sign up with email and password
  Future<Either<Failure, UserEntity>> signUpWithEmailAndPassword(
    String email,
    String password,
    String name,
  );

  /// Sign up with email, password, name and photo
  Future<Either<Failure, UserEntity>> signUpWithEmailAndPasswordAndPhoto(
    String email,
    String password,
    String name,
    String? photoPath,
  );

  /// Sign out current user
  Future<Either<Failure, void>> signOut();

  /// Get current user
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  /// Listen to auth state changes
  Stream<UserEntity?> authStateChanges();
}
