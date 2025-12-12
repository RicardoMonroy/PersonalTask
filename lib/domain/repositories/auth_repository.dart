import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> getCurrentUser();
  Future<User> signInWithEmailPassword(String email, String password);
  Future<void> signOut();
  Stream<User?> get userStream;
}
