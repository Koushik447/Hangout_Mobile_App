import 'package:acadion_mobile_app/core/api/api_client.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/data/datasources/role_datasource.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/data/repos/role_repo_impl.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/i_repo/i_role_repo.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/usecases/get_roles_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final roleDatasourceProvider = Provider<RoleDatasource>((ref) {
  return RoleDatasource(ref.read(apiClientProvider));
});

final roleRepoProvider = Provider<IRoleRepo>((ref) {
  return RoleRepoImpl(ref.read(roleDatasourceProvider));
});

final getRolesUsecaseProvider = Provider<GetRolesUsecase>((ref) {
  return GetRolesUsecase(ref.read(roleRepoProvider));
});
