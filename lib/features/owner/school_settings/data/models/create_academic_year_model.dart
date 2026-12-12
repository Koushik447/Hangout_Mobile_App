import 'package:intl/intl.dart';

import '../../domain/entities/create_academic_year.dart';

class AcademicYearModel extends AcademicYear {
  AcademicYearModel({
    super.id,
    required super.name,
    required super.startDate,
    required super.endDate,
    required super.isCurrent,
    required super.schoolId,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'name': name,
      'startDate': DateFormat("yyyy-MM-dd").format(startDate),
      'endDate': DateFormat("yyyy-MM-dd").format(endDate),
      'isCurrent': isCurrent,
      'schoolId': schoolId,
    };
  }

  static AcademicYear fromJson(Map<String, dynamic> resultList) {
    return AcademicYearModel(
      id: resultList['_id'] ?? resultList['id'],
      name: resultList['name'],
      startDate: DateTime.parse(resultList['startDate']),
      endDate: DateTime.parse(resultList['endDate']),
      isCurrent: resultList['isCurrent'],
      schoolId: resultList['schoolId']??" ",
    );
  }

  static AcademicYearModel fromEntity(AcademicYear academicYear) {
    return AcademicYearModel(
      id: academicYear.id,
      name: academicYear.name,
      startDate: academicYear.startDate,
      endDate: academicYear.endDate,
      isCurrent: academicYear.isCurrent,
      schoolId: academicYear.schoolId,
    );
  }
}
