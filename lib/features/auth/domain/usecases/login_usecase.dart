import 'package:acadion_mobile_app/features/auth/domain/i_repos/i_auth_repository.dart';
import '../../../../core/api/api_response.dart';
import '../entities/owner.dart';

class LoginUsecase {
  final IAuthRepository _repository;

  LoginUsecase(this._repository);

  Future<ApiResponse<Owner>> call({required String email, required String password}) async {
    return await _repository.login(email: email, password: password);
  }
}