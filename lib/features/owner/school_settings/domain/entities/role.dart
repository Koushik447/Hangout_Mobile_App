class Role {
  final String id;
  final String schoolId;
  final String globalSourceId;
  final String name;
  final String code;
  final String description;
  final List<String> permissions;
  final bool isDefault;
  final bool isCustom;
  final bool isSystemProtected;
  final int sortOrder;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Role({
    required this.id,
    required this.schoolId,
    required this.globalSourceId,
    required this.name,
    required this.code,
    required this.description,
    required this.permissions,
    required this.isDefault,
    required this.isCustom,
    required this.isSystemProtected,
    required this.sortOrder,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
}
