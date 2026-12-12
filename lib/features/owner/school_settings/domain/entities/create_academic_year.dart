
class AcademicYear {
  final String? id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final bool isCurrent;
  final String schoolId;

  AcademicYear({
    this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.isCurrent,
    required this.schoolId,
  });

}