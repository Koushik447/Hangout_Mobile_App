import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/designation.dart';

abstract class IDesignationRepo {
  Future<ApiResponse<List<Designation>>> getDesignation(String schoolId);
  Future<ApiResponse> createDesignation(Designation designation);
}