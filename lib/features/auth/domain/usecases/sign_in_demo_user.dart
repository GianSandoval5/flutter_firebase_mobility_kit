import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SignInDemoUser {
  const SignInDemoUser(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call(AppUserRole role) {
    return _repository.signInDemoUser(role);
  }
}
