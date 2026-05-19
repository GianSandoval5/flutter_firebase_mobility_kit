import '../entities/app_user.dart';

abstract interface class AuthRepository {
  Stream<AppUser?> watchCurrentUser();

  Future<AppUser> signInDemoUser(AppUserRole role);

  Future<void> signOut();
}
