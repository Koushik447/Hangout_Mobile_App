

import 'package:acadion_mobile_app/features/owner/school_settings/data/repos/department_repo_impl.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/i_repo/department_repo.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/usecases/create_department_usecase.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/usecases/get_department_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_client.dart';
import '../data/datasources/department_remote_datasource.dart';


final remoteDatasourceProvider = Provider<DepartmentRemoteDatasource>((ref){
  return DepartmentRemoteDatasourceImpl(ref.read(apiClientProvider));
});

final departmentRepoProvider = Provider<IDepartmentRepo>((ref){
  return DepartmentRepoImpl(ref.read(remoteDatasourceProvider));
});

final getDepartmentUsecaseProvider = Provider<GetDepartmentUsecase>((ref){
  return GetDepartmentUsecase(ref.read(departmentRepoProvider));
});

final createDepartmentUsecaseProvider = Provider<CreateDepartmentUsecase>((ref) {
  return CreateDepartmentUsecase(ref.read(departmentRepoProvider));
},

);