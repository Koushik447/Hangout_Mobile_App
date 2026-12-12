class AcademicYearMin {
  final String id;
  final String name;

  AcademicYearMin({
    required this.id,
    required this.name,
  });

  factory AcademicYearMin.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return AcademicYearMin(
        id: json['_id'] ?? json['id'] ?? '',
        name: json['name'] ?? '',
      );
    } else if (json is String) {
      return AcademicYearMin(
        id: json,
        name: '',
      );
    }
    return AcademicYearMin(id: '', name: '');
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
      };
}

class Pagination {
  final int total;
  final int page;
  final int limit;
  final int pages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.pages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      pages: json['pages'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'total': total,
        'page': page,
        'limit': limit,
        'pages': pages,
      };
}

class Holiday {
  final String id;
  final String school;
  final AcademicYearMin? academicYear;
  final String name;
  final String description;
  final String type; // NATIONAL, STATE, RELIGIOUS, SCHOOL, VACATION, WEEKEND, OTHER
  final DateTime startDate;
  final DateTime endDate;
  final bool isRecurring;
  final String applicableTo; // ALL, STUDENTS_ONLY, TEACHERS_ONLY, SPECIFIC_STANDARDS
  final List<String> applicableStandards;
  final String colorCode;
  final bool isActive;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int durationDays;
  final bool isCurrentlyHoliday;

  Holiday({
    required this.id,
    required this.school,
    this.academicYear,
    required this.name,
    required this.description,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.isRecurring,
    required this.applicableTo,
    required this.applicableStandards,
    required this.colorCode,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.durationDays,
    required this.isCurrentlyHoliday,
  });

  factory Holiday.fromJson(Map<String, dynamic> json) {
    final createdByJson = json['createdBy'];
    String createdById = '';
    if (createdByJson is Map<String, dynamic>) {
      createdById = createdByJson['_id'] ?? createdByJson['id'] ?? '';
    } else if (createdByJson is String) {
      createdById = createdByJson;
    }

    return Holiday(
      id: json['_id'] ?? json['id'] ?? '',
      school: json['school'] ?? '',
      academicYear: json['academicYear'] != null
          ? AcademicYearMin.fromJson(json['academicYear'])
          : null,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? 'OTHER',
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate']).toLocal()
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate']).toLocal()
          : DateTime.now(),
      isRecurring: json['isRecurring'] ?? false,
      applicableTo: json['applicableTo'] ?? 'ALL',
      applicableStandards: (json['applicableStandards'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      colorCode: json['colorCode'] ?? '#dc3545',
      isActive: json['isActive'] ?? true,
      createdBy: createdById,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt']).toLocal()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt']).toLocal()
          : DateTime.now(),
      durationDays: json['durationDays'] ?? 1,
      isCurrentlyHoliday: json['isCurrentlyHoliday'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'school': school,
        'academicYear': academicYear?.toJson(),
        'name': name,
        'description': description,
        'type': type,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'isRecurring': isRecurring,
        'applicableTo': applicableTo,
        'applicableStandards': applicableStandards,
        'colorCode': colorCode,
        'isActive': isActive,
        'createdBy': createdBy,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'durationDays': durationDays,
        'isCurrentlyHoliday': isCurrentlyHoliday,
      };
}

class HolidayResult {
  final List<Holiday> holidays;
  final Pagination pagination;

  HolidayResult({
    required this.holidays,
    required this.pagination,
  });

  factory HolidayResult.fromJson(Map<String, dynamic> json) {
    return HolidayResult(
      holidays: (json['holidays'] as List?)
              ?.map((e) => Holiday.fromJson(e))
              .toList() ??
          [],
      pagination: json['pagination'] != null
          ? Pagination.fromJson(json['pagination'])
          : Pagination(total: 0, page: 1, limit: 10, pages: 1),
    );
  }
}
