
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_client.dart';
import '../data/datasources/student_manager_remote_datasource.dart';
import '../data/repos/student_manager_repo_impl.dart';
import '../domain/i_repos/i_student_manager_repo.dart';

final studentManagerDatasourceProvider = Provider<IStudentManagerRemoteDatasource> ((ref) => StudentManagerRemoteDatasource(ref.read(apiClientProvider)));

final studentRepositoryProvider = Provider<IStudentManagerRepo>((ref) {
  final remote = ref.watch(studentManagerDatasourceProvider);

  return StudentManagerRepoImpl(remote);
});