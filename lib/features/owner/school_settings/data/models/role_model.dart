import '../../domain/entities/role.dart';

class RoleModel extends Role {
  const RoleModel({
    required super.id,
    required super.schoolId,
    required super.globalSourceId,
    required super.name,
    required super.code,
    required super.description,
    required super.permissions,
    required super.isDefault,
    required super.isCustom,
    required super.isSystemProtected,
    required super.sortOrder,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
  });

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    return RoleModel(
      id: json['_id'] ?? '',
      schoolId: json['school'] ?? '',
      globalSourceId: json['globalSource'] ?? '',
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      description: json['description'] ?? '',
      permissions: List<String>.from(json['permissions'] ?? []),
      isDefault: json['isDefault'] ?? false,
      isCustom: json['isCustom'] ?? false,
      isSystemProtected: json['isSystemProtected'] ?? false,
      sortOrder: json['sortOrder'] ?? 0,
      isActive: json['isActive'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'school': schoolId,
      'globalSource': globalSourceId,
      'name': name,
      'code': code,
      'description': description,
      'permissions': permissions,
      'isDefault': isDefault,
      'isCustom': isCustom,
      'isSystemProtected': isSystemProtected,
      'sortOrder': sortOrder,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
