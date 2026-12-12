import 'dart:async';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/role.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/usecases/get_roles_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../dashboard/presentation/providers/active_school_controller.dart';
import '../../di/role_di.dart';

part 'get_roles_controller.g.dart';

@riverpod
class GetRolesController extends _$GetRolesController {
  GetRolesUsecase get _getRolesUsecase => ref.read(getRolesUsecaseProvider);

  @override
  FutureOr<List<Role>> build() async {
    final activeSchool = ref.watch(activeSchoolControllerProvider);
    final schoolId = activeSchool?.id ?? '';
    if (schoolId.isEmpty) {
      return [];
    }
    final response = await _getRolesUsecase.call(schoolId);
    if (response.success) {
      return response.data ?? [];
    }
    throw Exception(response.message ?? "Failed to load roles");
  }

  void refresh() {
    ref.invalidateSelf();
  }
}
