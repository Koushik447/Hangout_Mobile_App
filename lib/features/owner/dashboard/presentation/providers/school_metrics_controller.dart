import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../di/owner_dashboard_providers.dart';
import '../../domain/entities/school_metrics.dart';
import 'owner_profile_controller.dart';
import 'active_school_controller.dart';

final schoolMetricsControllerProvider = AsyncNotifierProvider<SchoolMetricsController, SchoolMetrics>(() {
  return SchoolMetricsController();
});

class SchoolMetricsController extends AsyncNotifier<SchoolMetrics> {
  @override
  Future<SchoolMetrics> build() async {
    // We watch the activeSchoolControllerProvider.
    // If the selected school changes, this metrics provider will re-fetch automatically.
    final activeSchool = ref.watch(activeSchoolControllerProvider);
    final schoolId = activeSchool?.id ?? '';

    if (schoolId.isEmpty) {
      throw Exception("No school selected to fetch metrics.");
    }

    return _fetchMetrics(schoolId);
  }

  Future<SchoolMetrics> _fetchMetrics(String schoolId) async {
    final repo = ref.read(ownerRepositoryProvider);
    final response = await repo.getDashboardMetrics(schoolId);

    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw Exception(response.message);
    }
  }

  // Allow manual refresh (e.g., Pull-to-refresh)
  Future<void> refreshMetrics() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final activeSchool = ref.read(activeSchoolControllerProvider);
      final schoolId = activeSchool?.id ?? '';
      if (schoolId.isEmpty) {
        throw Exception("No school selected");
      }
      return _fetchMetrics(schoolId);
    });
  }
}