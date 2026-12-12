
import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/designation.dart';

import '../i_repo/i_designation_repo.dart';

class GetDesignationUsecase {
  final IDesignationRepo _designationRepo;

  GetDesignationUsecase(this._designationRepo);

  Future<ApiResponse<List<Designation>>> call(String schoolId){
    return _designationRepo.getDesignation(schoolId);
  }
}