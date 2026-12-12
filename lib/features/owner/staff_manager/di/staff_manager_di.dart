import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_client.dart';
import '../data/datasources/staff_manager_remote_datasource.dart';
import '../data/repos/staff_manager_repo_impl.dart';
import '../domain/i_repo/i_staff_manager_repo.dart';
import '../domain/usecases/staff_manager__usecase.dart';

final staffManagerDatasourceProvider = Provider<IStaffManagerRemoteDatasource>((ref) {
  return StaffManagerRemoteDatasource(ref.watch(apiClientProvider));
});

final staffManagerRepoProvider = Provider<IStaffManagerRepo>((ref) {
  final remote = ref.watch(staffManagerDatasourceProvider);
  return StaffManagerRepoImpl(remote);
});

final getStaffUsecaseProvider = Provider<GetStaffUsecase>((ref) {
  final repo = ref.watch(staffManagerRepoProvider);
  return GetStaffUsecase(repo);
});

final createStaffUsecaseProvider = Provider<CreateStaffUsecase>((ref) {
  final repo = ref.watch(staffManagerRepoProvider);
  return CreateStaffUsecase(repo);
});