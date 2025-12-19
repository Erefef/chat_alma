import '../entities/user_entity.dart';

abstract class AuthRepository {
  // Регистрация
  Future<UserEntity> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  });

  // Вход
  Future<UserEntity> signInWithEmail({
    required String email,
    required String password,
  });

  // Выход
  Future<void> signOut();

  // Получение текущего пользователя
  Future<UserEntity?> getCurrentUser();

  // Проверка авторизации
  bool isLoggedIn();

  // Сброс пароля
  Future<void> resetPassword(String email);
}