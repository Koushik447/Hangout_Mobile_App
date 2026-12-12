import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/department.dart';

class DepartmentModel extends Department {
  DepartmentModel({
    required super.school,
    required super.name,
    required super.description,
    required super.code,
    required super.isAcademic,
    required super.isDefault,
    required super.isActive,
  });

  static Department fromJson(Map<String, dynamic> json){
    print("department json convert to entity $json");
    return Department(
      id: json["_id"] ?? "",
      school: json["school"] ?? "",
      name: json["name"] ?? "",
      description: json["description"] ?? "",
      code: json["code"] ?? "",
      isAcademic: json["isAcademic"] ?? true,
      isDefault: json["isDefault"] ?? true,
      isActive: json["isActive"] ?? true,
    );
  }

  static Map<String, dynamic> toJson(Department department){
    return {
      "school": department.school,
      "name": department.name,
      "description": department.description,
      "code": department.code,
      "isAcademic": department.isAcademic,
      "isDefault": department.isDefault,
      "isActive": department.isActive,
    };
  }
}
