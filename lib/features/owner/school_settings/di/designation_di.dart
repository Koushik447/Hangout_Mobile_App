

import 'package:acadion_mobile_app/features/owner/school_settings/data/datasources/designation_datasource.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/data/repos/designation_repo_impl.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/usecases/get_designation_usecase.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/usecases/create_designation_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_client.dart';
import '../domain/i_repo/i_designation_repo.dart';

final remoteDatasourceProvider = Provider<DesignationDatasource>(
  (ref) {
    return DesignationDatasource(ref.read(apiClientProvider));
  },
);

final departmentRepoProvider = Provider<IDesignationRepo>(
  (ref) {
    return DesignationRepoImpl(ref.read(remoteDatasourceProvider));
  },
);

final getDesignationUsecaseProvider = Provider<GetDesignationUsecase>(
  (ref) {
    return GetDesignationUsecase(ref.read(departmentRepoProvider));
  },
);

final createDesignationUsecaseProvider = Provider<CreateDesignationUsecase>(
  (ref) {
    return CreateDesignationUsecase(ref.read(departmentRepoProvider));
  },
);