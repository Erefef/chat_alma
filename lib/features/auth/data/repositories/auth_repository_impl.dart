import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseClient _supabaseClient;

  AuthRepositoryImpl(this._supabaseClient);

  @override
  Future<UserEntity> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _supabaseClient.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
        },
      );

      if (response.user == null) {
        throw Exception('Ошибка регистрации: пользователь не создан');
      }

      // Создаем запись в таблице users
      final user = UserEntity(
        id: response.user!.id,
        email: email,
        name: name,
        createdAt: DateTime.now(),
      );

      await _supabaseClient
          .from('users')
          .upsert(user.toJson());

      return user;
    } catch (e) {
      throw Exception('Ошибка регистрации: ${e.toString()}');
    }
  }

  @override
  Future<UserEntity> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabaseClient.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Ошибка входа: неверные данные');
      }

      // Получаем данные пользователя из таблицы users
      final userData = await _supabaseClient
          .from('users')
          .select()
          .eq('id', response.user!.id)
          .single()
          .timeout(const Duration(seconds: 10));

      return UserEntity.fromJson(userData);
    } catch (e) {
      throw Exception('Ошибка входа: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _supabaseClient.auth.signOut();
    } catch (e) {
      throw Exception('Ошибка выхода: ${e.toString()}');
    }
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    try {
      final user = _supabaseClient.auth.currentUser;

      if (user == null) return null;

      final userData = await _supabaseClient
          .from('users')
          .select()
          .eq('id', user.id)
          .single()
          .timeout(const Duration(seconds: 10));

      return UserEntity.fromJson(userData);
    } catch (e) {
      return null;
    }
  }

  @override
  bool isLoggedIn() {
    return _supabaseClient.auth.currentUser != null;
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _supabaseClient.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw Exception('Ошибка сброса пароля: ${e.toString()}');
    }
  }
}