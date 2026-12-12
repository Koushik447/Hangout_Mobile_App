import 'dart:async';
import 'package:acadion_mobile_app/features/owner/staff_manager/presentation/providers/get_staff_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/staff_create_model.dart';
import '../../di/staff_manager_di.dart';

final staffCreateControllerProvider = AsyncNotifierProvider<StaffCreateController, void>(() {
  return StaffCreateController();
});

class StaffCreateController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    // Initial state is idle (data)
    return null;
  }

  Future<void> createStaff(StaffCreateModel staffModel) async {
    final usecase = ref.read(createStaffUsecaseProvider);

    state = const AsyncLoading();

    try {
      final response = await usecase(staffModel);

      if (response.success) {
        ref.invalidate(getStaffsProvider);
        state = const AsyncValue.data(null);
      } else {
        state = AsyncValue.error(response.message, StackTrace.current);
      }
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }}