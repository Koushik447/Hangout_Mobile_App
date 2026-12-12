import 'dart:async';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/create_academic_year.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/usecases/create_academic_year_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/api/api_response.dart';
import '../../di/academic_year_di.dart';
import '../../domain/usecases/get_academic_year_usecase.dart';

final academicYearProvider =
    AsyncNotifierProvider<AcademicYearController, List<AcademicYear>>(
      AcademicYearController.new,
    );

class AcademicYearController extends AsyncNotifier<List<AcademicYear>> {
  GetAcademicYearUsecase get _getUsecase =>
      ref.read(getAcademicYearUsecaseProvider);
  CreateAcademicYearUsecase get _createUsecase =>
      ref.read(createAcademicYearUsecaseProvider);

  @override
  Future<List<AcademicYear>> build() async {
    final response = await _getUsecase.call();
    if (!response.success) {
      throw Exception(response.message);
    }
    return response.data ?? [];
  }

  Future<ApiResponse<void>> createAcademicYear(
    AcademicYear academicYear,
  ) async {
    // Optional: Set loading state while creating
    state = const AsyncValue.loading();

    try {
      final response = await _createUsecase.call(academicYear);

      if (response.success) {
        // Refresh the list fetching logic
        ref.invalidateSelf();
      } else {
        // Handle business logic failure from API response
        state = AsyncValue.error(
          response.message ?? 'Failed to create academic year',
          StackTrace.current,
        );
      }
      return response;
    } catch (e, stackTrace) {
      // Handle unexpected exceptions (e.g., Network/Parsing issues)
      state = AsyncValue.error(e, stackTrace);

      // Return a failed ApiResponse so the UI try-catch block doesn't break
      return ApiResponse(success: false, message: e.toString());
    }
  }
}
