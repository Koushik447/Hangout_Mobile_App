class Designation {
  final String id;
  final String schoolId;
  final String globalSourceId;

  final String departmentId;
  final String departmentName;
  final String departmentCode;

  final String name;
  final String code;
  final String description;
  final int level;

  final bool isTeachingStaff;
  final bool isDefault;
  final bool isCustom;
  final int sortOrder;
  final bool isActive;

  final DateTime createdAt;
  final DateTime updatedAt;

  const Designation({
    required this.id,
    required this.schoolId,
    required this.globalSourceId,
    required this.departmentId,
    required this.departmentName,
    required this.departmentCode,
    required this.name,
    required this.code,
    required this.description,
    required this.level,
    required this.isTeachingStaff,
    required this.isDefault,
    required this.isCustom,
    required this.sortOrder,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
}