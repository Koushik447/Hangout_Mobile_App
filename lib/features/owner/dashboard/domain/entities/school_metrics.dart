class SchoolMetrics {
  final int totalStudents;
  final int activeStudents;
  final int totalEmployees;
  final int pendingLeaves;
  final AttendanceMetrics studentAttendance;
  final int admissionsLastMonth;
  final List<ClassEnrollment> classWiseEnrollment;

  SchoolMetrics({
    required this.totalStudents,
    required this.activeStudents,
    required this.totalEmployees,
    required this.pendingLeaves,
    required this.studentAttendance,
    required this.admissionsLastMonth,
    required this.classWiseEnrollment,
  });
}

class AttendanceMetrics {
  final int present;
  final int absent;
  final int totalMarked;

  AttendanceMetrics({required this.present, required this.absent, required this.totalMarked});
}

class ClassEnrollment {
  final String className;
  final int count;

  ClassEnrollment({required this.className, required this.count});
}