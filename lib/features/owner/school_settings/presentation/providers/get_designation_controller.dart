

import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/designation.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/usecases/get_designation_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di/designation_di.dart';
import '../../../dashboard/presentation/providers/active_school_controller.dart';

part 'get_designation_controller.g.dart';

@riverpod
class GetDesignationController extends _$GetDesignationController {

  GetDesignationUsecase get _getDesignationUsecase => ref.read(getDesignationUsecaseProvider);

  @override
  FutureOr<List<Designation>> build() async {
    final activeSchool = ref.watch(activeSchoolControllerProvider);
    final schoolId = activeSchool?.id ?? '';
    if (schoolId.isEmpty) {
      return [];
    }
    final response = await _getDesignationUsecase.call(schoolId);
    if (response.success) {
      return response.data ?? [];
    }
    throw Exception(response.message ?? "Failed to load designations");
  }

  void refresh() {
    ref.invalidateSelf();
  }
}