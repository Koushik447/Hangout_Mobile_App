
import '../../../../../core/api/api_response.dart';
import '../entities/create_academic_year.dart';
import '../i_repo/i_academic_year_repo.dart';

class GetAcademicYearUsecase {
  final IAcademicYearRepo repo;
  GetAcademicYearUsecase(this.repo);
  Future< ApiResponse<List<AcademicYear>>> call() async {
    return repo.getAcademicYears();
  }
}

