import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider, StateNotifier;
import 'package:intl/intl.dart';
import 'package:acadion_mobile_app/core/api/api_client.dart';
import 'package:acadion_mobile_app/core/api/api_response.dart';
import '../model/holiday_model.dart';
import '../repo/holiday_repo.dart';

class HolidayFilterState {
  final String searchName;
  final String? academicYearId;
  final String? type; // ALL, NATIONAL, STATE, RELIGIOUS, SCHOOL, VACATION, WEEKEND, OTHER
  final String? applicableTo; // ALL, STUDENTS_ONLY, TEACHERS_ONLY, SPECIFIC_STANDARDS
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool? isRecurring;
  final int? month;
  final int? year;
  final int page;
  final int limit;

  HolidayFilterState({
    this.searchName = '',
    this.academicYearId,
    this.type = 'ALL',
    this.applicableTo = 'ALL',
    this.fromDate,
    this.toDate,
    this.isRecurring,
    this.month,
    this.year,
    this.page = 1,
    this.limit = 10,
  });

  HolidayFilterState copyWith({
    String? searchName,
    String? academicYearId,
    String? type,
    String? applicableTo,
    DateTime? fromDate,
    DateTime? toDate,
    bool? isRecurring,
    int? month,
    int? year,
    int? page,
    int? limit,
  }) {
    return HolidayFilterState(
      searchName: searchName ?? this.searchName,
      academicYearId: academicYearId ?? this.academicYearId,
      type: type ?? this.type,
      applicableTo: applicableTo ?? this.applicableTo,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      isRecurring: isRecurring ?? this.isRecurring,
      month: month ?? this.month,
      year: year ?? this.year,
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }
}

class HolidayFilterNotifier extends StateNotifier<HolidayFilterState> {
  HolidayFilterNotifier() : super(HolidayFilterState());

  void setSearchName(String name) {
    state = state.copyWith(searchName: name, page: 1);
  }

  void setAcademicYearId(String? id) {
    state = state.copyWith(academicYearId: id, page: 1);
  }

  void setType(String? type) {
    state = state.copyWith(type: type, page: 1);
  }

  void setApplicableTo(String? applicableTo) {
    state = state.copyWith(applicableTo: applicableTo, page: 1);
  }

  void setDateRange(DateTime? from, DateTime? to) {
    state = state.copyWith(fromDate: from, toDate: to, page: 1);
  }

  void setIsRecurring(bool? isRecurring) {
    state = state.copyWith(isRecurring: isRecurring, page: 1);
  }

  void setMonthAndYear(int? month, int? year) {
    state = state.copyWith(month: month, year: year, page: 1);
  }

  void setPage(int page) {
    state = state.copyWith(page: page);
  }

  void clearFilters() {
    state = HolidayFilterState();
  }
}

final holidayRepoProvider = Provider<HolidayRepo>((ref) {
  final dio = ref.watch(apiClientProvider);
  return HolidayRepo(dio);
});

final holidayFilterProvider =
    StateNotifierProvider<HolidayFilterNotifier, HolidayFilterState>((ref) {
  return HolidayFilterNotifier();
});

final holidaysListProvider =
    FutureProvider<ApiResponse<HolidayResult>>((ref) async {
  final repo = ref.watch(holidayRepoProvider);
  final filter = ref.watch(holidayFilterProvider);

  String? fromDateStr;
  String? toDateStr;
  if (filter.fromDate != null) {
    fromDateStr = DateFormat('yyyy-MM-dd').format(filter.fromDate!);
  }
  if (filter.toDate != null) {
    toDateStr = DateFormat('yyyy-MM-dd').format(filter.toDate!);
  }

  return await repo.getHolidays(
    academicYearId: filter.academicYearId,
    type: filter.type,
    name: filter.searchName,
    applicableTo: filter.applicableTo,
    fromDate: fromDateStr,
    toDate: toDateStr,
    isRecurring: filter.isRecurring,
    month: filter.month,
    year: filter.year,
    page: filter.page,
    limit: filter.limit,
  );
});
