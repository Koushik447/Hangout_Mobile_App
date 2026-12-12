import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:acadion_mobile_app/core/api/api_client.dart';
import 'package:acadion_mobile_app/core/api/api_response.dart';
import '../models/subject_model.dart';
import '../repo/subject_repo.dart';

final subjectRepoProvider = Provider<SubjectRepo>((ref) {
  final dio = ref.watch(apiClientProvider);
  return SubjectRepo(dio);
});

class SubjectsListNotifier extends AsyncNotifier<ApiResponse<List<SubjectModel>>> {
  @override
  FutureOr<ApiResponse<List<SubjectModel>>> build() async {
    return await _fetchSubjects();
  }

  Future<ApiResponse<List<SubjectModel>>> _fetchSubjects({String? schoolId}) async {
    final repo = ref.read(subjectRepoProvider);
    return await repo.getSubjects(schoolId: schoolId);
  }

  Future<void> refresh({String? schoolId}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchSubjects(schoolId: schoolId));
  }
}

final subjectsListProvider = AsyncNotifierProvider<SubjectsListNotifier, ApiResponse<List<SubjectModel>>>(() {
  return SubjectsListNotifier();
});

class CreateSubjectNotifier extends AsyncNotifier<SubjectModel?> {
  @override
  FutureOr<SubjectModel?> build() {
    return null;
  }

  Future<bool> createSubject(Map<String, dynamic> data) async {
    state = const AsyncLoading();
    final repo = ref.read(subjectRepoProvider);
    final response = await repo.createSubject(data);
    if (response.success && response.data != null) {
      state = AsyncData(response.data);
      // Automatically refresh the subjects list
      ref.read(subjectsListProvider.notifier).refresh(schoolId: data['schoolId']);
      return true;
    } else {
      state = AsyncError(response.message, StackTrace.current);
      return false;
    }
  }
}

final createSubjectProvider = AsyncNotifierProvider<CreateSubjectNotifier, SubjectModel?>(() {
  return CreateSubjectNotifier();
});
