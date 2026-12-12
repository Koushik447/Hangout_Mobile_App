import 'dart:async';
import 'package:acadion_mobile_app/features/owner/dashboard/presentation/providers/active_school_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/staff.dart';
import '../../di/staff_manager_di.dart';

final getStaffsProvider = AsyncNotifierProvider<GetStaffController, List<Staff>>(() {
  return GetStaffController();
});

class GetStaffController extends AsyncNotifier<List<Staff>> {
  @override
  Future<List<Staff>> build() async {
    final activeSchool = ref.watch(activeSchoolControllerProvider);
    final schoolId = activeSchool?.id ?? '';

    if (schoolId.isEmpty) {
      return []; 
    }

    return _fetchStaffs(schoolId);
  }

  Future<List<Staff>> _fetchStaffs(String schoolId) async {
    final usecase = ref.read(getStaffUsecaseProvider);
    final response = await usecase(schoolId);

    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw Exception(response.message);
    }
  }

  Future<void> refreshStaffs() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final activeSchool = ref.read(activeSchoolControllerProvider);
      final schoolId = activeSchool?.id ?? '';
      if (schoolId.isEmpty) return [];
      return _fetchStaffs(schoolId);
    });
  }
}
