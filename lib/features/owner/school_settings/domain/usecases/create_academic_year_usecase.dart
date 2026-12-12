
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/create_academic_year.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/i_repo/i_academic_year_repo.dart';

import '../../../../../core/api/api_response.dart';

class CreateAcademicYearUsecase {

  final IAcademicYearRepo repo;

  CreateAcademicYearUsecase(this.repo);

  Future<ApiResponse<void>> call(AcademicYear academicYear) async {
    return repo.createAcademicYear(academicYear);
  }
}