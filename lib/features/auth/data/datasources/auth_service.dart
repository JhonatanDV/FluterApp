import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:interview_ai/features/auth/domain/entities/user_entity.dart';

class AuthService {
  final SupabaseClient _supabase;

  AuthService(this._supabase);

  /// Sign in with email and password
  Future<UserEntity> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.user == null) {
      throw Exception('Sign in failed');
    }

    return UserEntity(
      id: response.user!.id,
      email: response.user!.email!,
      name: response.user!.userMetadata?['name'] as String?,
      photoUrl: response.user!.userMetadata?['photo_url'] as String?,
      createdAt: DateTime.parse(response.user!.createdAt),
    );
  }

  /// Sign up with email and password
  Future<UserEntity> signUpWithEmailAndPassword(
    String email,
    String password,
    String name,
  ) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
    );

    if (response.user == null) {
      throw Exception('Sign up failed');
    }

    return UserEntity(
      id: response.user!.id,
      email: response.user!.email!,
      name: name,
      createdAt: DateTime.parse(response.user!.createdAt),
    );
  }

  /// Sign up with email, password, name and photo
  Future<UserEntity> signUpWithEmailAndPasswordAndPhoto(
    String email,
    String password,
    String name,
    String? photoPath,
  ) async {
    String? photoUrl;

    // Upload photo to Supabase Storage if provided
    if (photoPath != null) {
      try {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${email.split('@')[0]}.jpg';
        final file = File(photoPath);
        final bytes = await file.readAsBytes();

        await _supabase.storage.from('user-photos').uploadBinary(
          fileName,
          bytes,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );

        photoUrl = _supabase.storage.from('user-photos').getPublicUrl(fileName);
      } catch (e) {
        // If photo upload fails (e.g., bucket not found), proceed without photo
        // The sign up will still succeed, but without the profile photo
        photoUrl = null;
      }
    }

    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'name': name,
        'photo_url': photoUrl,
      },
    );

    if (response.user == null) {
      throw Exception('Sign up failed');
    }

    return UserEntity(
      id: response.user!.id,
      email: response.user!.email!,
      name: name,
      photoUrl: photoUrl,
      createdAt: DateTime.parse(response.user!.createdAt),
    );
  }

  /// Sign out current user
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  /// Get current user
  Future<UserEntity?> getCurrentUser() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    // Try to get profile data from database first
    try {
      final profileResponse = await _supabase
          .from('profiles')
          .select('name, photo_url')
          .eq('id', user.id)
          .single();

      return UserEntity(
        id: user.id,
        email: user.email!,
        name: profileResponse['name'] as String?,
        photoUrl: profileResponse['photo_url'] as String?,
        createdAt: DateTime.parse(user.createdAt),
      );
    } catch (e) {
      // Fallback to user metadata if profile query fails
      return UserEntity(
        id: user.id,
        email: user.email!,
        name: user.userMetadata?['name'] as String?,
        photoUrl: user.userMetadata?['photo_url'] as String?,
        createdAt: DateTime.parse(user.createdAt),
      );
    }
  }

  /// Listen to auth state changes
  Stream<UserEntity?> authStateChanges() {
    return _supabase.auth.onAuthStateChange.asyncMap((event) async {
      final user = event.session?.user;
      if (user == null) return null;

      // Try to get profile data from database first
      try {
        final profileResponse = await _supabase
            .from('profiles')
            .select('name, photo_url')
            .eq('id', user.id)
            .single();

        return UserEntity(
          id: user.id,
          email: user.email!,
          name: profileResponse['name'] as String?,
          photoUrl: profileResponse['photo_url'] as String?,
          createdAt: DateTime.parse(user.createdAt),
        );
      } catch (e) {
        // Fallback to user metadata if profile query fails
        return UserEntity(
          id: user.id,
          email: user.email!,
          name: user.userMetadata?['name'] as String?,
          photoUrl: user.userMetadata?['photo_url'] as String?,
          createdAt: DateTime.parse(user.createdAt),
        );
      }
    });
  }
}
