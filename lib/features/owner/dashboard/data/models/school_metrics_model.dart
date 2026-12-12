import '../../domain/entities/school_metrics.dart';

class SchoolMetricsModel extends SchoolMetrics {
  SchoolMetricsModel({
    required super.totalStudents,
    required super.activeStudents,
    required super.totalEmployees,
    required super.pendingLeaves,
    required super.studentAttendance,
    required super.admissionsLastMonth,
    required super.classWiseEnrollment,
  });

  factory SchoolMetricsModel.fromJson(Map<String, dynamic> json) {
    final students = json['students'] ?? {};
    final attendance = json['attendance']?['today'] ?? {};
    final enrollments = (json['students']?['classWiseEnrollment'] as List? ?? [])
        .map((e) => ClassEnrollment(
        className: e['standardName'] ?? 'Unknown',
        count: e['count'] ?? 0))
        .toList();

    return SchoolMetricsModel(
      totalStudents: students['total'] ?? 0,
      activeStudents: students['active'] ?? 0,
      totalEmployees: json['overview']?['totalEmployees'] ?? 0,
      pendingLeaves: json['pendingLeaves']?['total'] ?? 0,
      admissionsLastMonth: json['admissions']?['lastMonth'] ?? 0,
      studentAttendance: AttendanceMetrics(
        present: attendance['present'] ?? 0,
        absent: attendance['absent'] ?? 0,
        totalMarked: attendance['totalMarked'] ?? 0,
      ),
      classWiseEnrollment: enrollments,
    );
  }
}