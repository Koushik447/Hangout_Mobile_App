
import 'package:acadion_mobile_app/features/owner/school_settings/data/repos/academic_year_repo_impl.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/i_repo/i_academic_year_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_client.dart';
import '../data/datasources/academic_year_remote_datasource.dart';
import '../domain/usecases/create_academic_year_usecase.dart';
import '../domain/usecases/get_academic_year_usecase.dart';

final academicYearRemoteDatasourceProvider = Provider<AcademicYearRemoteDatasource>(
  (ref) {

    return AcademicYearRemoteDatasourceImpl(ref.read(apiClientProvider));
  },
);

final academicYearRepoProvider = Provider<IAcademicYearRepo>((ref) {

  return AcademicYearRepoImpl(ref.read(academicYearRemoteDatasourceProvider));
},);

final getAcademicYearUsecaseProvider = Provider<GetAcademicYearUsecase>((ref) {
  return GetAcademicYearUsecase(ref.read(academicYearRepoProvider));
},);

final createAcademicYearUsecaseProvider = Provider<CreateAcademicYearUsecase>((ref) {
  return CreateAcademicYearUsecase(ref.read(academicYearRepoProvider));
},);
