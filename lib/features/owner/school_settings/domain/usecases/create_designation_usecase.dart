import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/designation.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/i_repo/i_designation_repo.dart';

class CreateDesignationUsecase {
  final IDesignationRepo designationRepo;

  CreateDesignationUsecase(this.designationRepo);

  Future<ApiResponse<void>> call(Designation designation) {
    return designationRepo.createDesignation(designation);
  }
}
