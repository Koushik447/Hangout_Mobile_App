import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/owner_profile.dart';
import 'owner_profile_controller.dart';

part 'active_school_controller.g.dart';

@riverpod
class ActiveSchoolController extends _$ActiveSchoolController {
  @override
  SchoolEntity? build() {
    final schoolsAsync = ref.watch(schoolsProvider);
    final schools = schoolsAsync.value ?? [];
    if (schools.isEmpty) return null;
    return schools.first;
  }

  void switchSchool(SchoolEntity school) {
    state = school;
  }
}
