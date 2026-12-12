import 'package:acadion_mobile_app/core/storage/secure_storage.dart';
import 'package:acadion_mobile_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_client.dart';
import '../data/datasources/auth_remote_data_source.dart';
import '../data/repos/auth_repository_impl.dart';
import '../domain/i_repos/i_auth_repository.dart';
import '../domain/usecases/register_owner_usecase.dart';

// 1. Remote Data Source Provider
final authRemoteDataSourceProvider = Provider<IAuthRemoteDataSource>((ref) {
  final dio = ref.watch(apiClientProvider);
  return AuthRemoteDataSourceImpl(dio);
});

// 2. Repository Provider
final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return AuthRepositoryImpl(remoteDataSource, secureStorage);
});

// 3. UseCase Provider
final registerOwnerUseCaseProvider = Provider<RegisterOwnerUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return RegisterOwnerUseCase(repository);
});

final loginUseCaseProvider = Provider<LoginUsecase>((ref){
  final repository = ref.watch(authRepositoryProvider);
  return LoginUsecase(repository);
});
