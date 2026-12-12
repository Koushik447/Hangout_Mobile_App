import '../i_repos/i_auth_repository.dart';

class RegisterOwnerUseCase {
  final IAuthRepository _repository;

  RegisterOwnerUseCase(this._repository);

  Future<void> call({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    return await _repository.registerOwner(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
    );
  }
}
