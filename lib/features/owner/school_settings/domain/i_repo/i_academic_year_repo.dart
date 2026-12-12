import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/create_academic_year.dart';

abstract class IAcademicYearRepo {
  Future<ApiResponse<void>> createAcademicYear(AcademicYear academicYear);
  Future<ApiResponse<List<AcademicYear>>> getAcademicYears();
}