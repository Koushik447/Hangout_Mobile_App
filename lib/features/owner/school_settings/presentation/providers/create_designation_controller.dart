import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../di/designation_di.dart';
import '../../domain/entities/designation.dart';

part 'create_designation_controller.g.dart';

@riverpod
class CreateDesignationController extends _$CreateDesignationController {
  @override
  FutureOr<void> build() {}

  Future<void> createDesignation(Designation designation) async {
    state = const AsyncValue.loading();
    try {
      final response = await ref.read(createDesignationUsecaseProvider).call(designation);
      if (response.success) {
        state = const AsyncValue.data(null);
      } else {
        state = AsyncValue.error(response.message, StackTrace.current);
      }
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }
}
