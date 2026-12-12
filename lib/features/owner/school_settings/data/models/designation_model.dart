import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/designation.dart';

class DesignationModel extends Designation {
  DesignationModel({
    required super.id,
    required super.schoolId,
    required super.globalSourceId,
    required super.departmentId,
    required super.departmentName,
    required super.departmentCode,
    required super.name,
    required super.code,
    required super.description,
    required super.level,
    required super.isTeachingStaff,
    required super.isDefault,
    required super.isCustom,
    required super.sortOrder,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
  });

  factory DesignationModel.fromJson(Map<String, dynamic> json) {
    final department = json['department'] as Map<String, dynamic>?;

    return DesignationModel(
      id: json['_id'] ?? '',
      schoolId: json['school'] ?? '',
      globalSourceId: json['globalSource'] ?? '',

      departmentId: department?['_id'] ?? '',
      departmentName: department?['name'] ?? '',
      departmentCode: department?['code'] ?? '',

      name: json['name'] ?? '',
      code: json['code'] ?? '',
      description: json['description'] ?? '',
      level: json['level'] ?? 0,

      isTeachingStaff: json['isTeachingStaff'] ?? false,
      isDefault: json['isDefault'] ?? false,
      isCustom: json['isCustom'] ?? false,
      sortOrder: json['sortOrder'] ?? 0,
      isActive: json['isActive'] ?? false,

      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'school': schoolId,
      'globalSource': globalSourceId,
      'department': {
        '_id': departmentId,
        'name': departmentName,
        'code': departmentCode,
      },
      'name': name,
      'code': code,
      'description': description,
      'level': level,
      'isTeachingStaff': isTeachingStaff,
      'isDefault': isDefault,
      'isCustom': isCustom,
      'sortOrder': sortOrder,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Designation toEntity() {
    return Designation(
      id: id,
      schoolId: schoolId,
      globalSourceId: globalSourceId,
      departmentId: departmentId,
      departmentName: departmentName,
      departmentCode: departmentCode,
      name: name,
      code: code,
      description: description,
      level: level,
      isTeachingStaff: isTeachingStaff,
      isDefault: isDefault,
      isCustom: isCustom,
      sortOrder: sortOrder,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory DesignationModel.fromEntity(Designation entity) {
    return DesignationModel(
      id: entity.id,
      schoolId: entity.schoolId,
      globalSourceId: entity.globalSourceId,
      departmentId: entity.departmentId,
      departmentName: entity.departmentName,
      departmentCode: entity.departmentCode,
      name: entity.name,
      code: entity.code,
      description: entity.description,
      level: entity.level,
      isTeachingStaff: entity.isTeachingStaff,
      isDefault: entity.isDefault,
      isCustom: entity.isCustom,
      sortOrder: entity.sortOrder,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
