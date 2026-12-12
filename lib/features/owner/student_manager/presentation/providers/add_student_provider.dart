import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../di/student_manager_di.dart';
import '../../domain/entities/admission.dart';
import '../../data/models/admission_model.dart';

final studentRegistrationControllerProvider = AsyncNotifierProvider<StudentRegistrationController, void>(() {
  return StudentRegistrationController();
});

class StudentRegistrationController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    // Initial state is just 'idle'
  }

  Future<void> registerStudent(StudentRegistration student) async {
    state = const AsyncLoading();

    // We convert Entity to Model for the toJson()
    final studentModel = StudentRegistrationModel.fromEntity(student);

    final repo = ref.read(studentRepositoryProvider);
    final result = await repo.createStudent(studentModel);

    if (result.success) {
      state = const AsyncData(null);
    } else {
      state = AsyncError(result.message, StackTrace.current);
    }
  }

}