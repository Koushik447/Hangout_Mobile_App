import '../../../../../core/helper/log.dart';
import '../../domain/entities/staff.dart';

class StaffModel extends Staff {
  const StaffModel({
    required super.id,
    required super.schoolId,
    required super.userId,
    required super.firstName,
    required super.lastName,
    required super.gender,
    required super.dob,
    required super.phone,
    required super.email,
    required super.employeeCode,
    required super.joiningDate,
    required super.designation,
    required super.department,
    required super.employmentType,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
    required super.roleId,
    required super.role,
    super.userData,
    super.roleData,
    super.departmentData,
    super.designationData,
  });

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    try {
      if (value is String) {
        return DateTime.parse(value);
      }
      return DateTime.now();
    } catch (_) {
      return DateTime.now();
    }
  }

  /// JSON → Model
  factory StaffModel.fromJson(Map<String, dynamic> json) {
    Log.i("staff json $json");

    final userVal = json['user'];
    String userId = '';
    String firstName = json['firstName'] ?? '';
    String lastName = json['lastName'] ?? '';
    String phone = json['phone'] ?? '';
    String email = json['email'] ?? '';
    String employeeCode = json['employeeCode'] ?? '';
    StaffUser? parsedUser;

    if (userVal is Map) {
      userId = userVal['_id'] ?? '';
      if (firstName.isEmpty) firstName = userVal['firstName'] ?? '';
      if (lastName.isEmpty) lastName = userVal['lastName'] ?? '';
      if (phone.isEmpty) phone = userVal['phoneNumber'] ?? '';
      if (email.isEmpty) email = userVal['email'] ?? '';
      if (employeeCode.isEmpty) employeeCode = userVal['userId'] ?? '';
      
      parsedUser = StaffUser(
        id: userVal['_id'] ?? '',
        userId: userVal['userId'] ?? '',
        firstName: userVal['firstName'] ?? '',
        lastName: userVal['lastName'] ?? '',
        email: userVal['email'] ?? '',
        phone: userVal['phoneNumber'] ?? '',
        accountType: userVal['accountType'] ?? '',
      );
    } else if (userVal is String) {
      userId = userVal;
    }

    final designationVal = json['designation'];
    String designationStr = '';
    StaffDesignation? parsedDesignation;
    if (designationVal is Map) {
      designationStr = designationVal['name'] ?? '';
      parsedDesignation = StaffDesignation(
        id: designationVal['_id'] ?? '',
        name: designationVal['name'] ?? '',
        code: designationVal['code'] ?? '',
        description: designationVal['description'] ?? '',
        isTeachingStaff: designationVal['isTeachingStaff'] ?? false,
      );
    } else if (designationVal is String) {
      designationStr = designationVal;
    }

    final departmentVal = json['department'];
    String departmentStr = '';
    StaffDepartment? parsedDepartment;
    if (departmentVal is Map) {
      departmentStr = departmentVal['name'] ?? '';
      parsedDepartment = StaffDepartment(
        id: departmentVal['_id'] ?? '',
        name: departmentVal['name'] ?? '',
        code: departmentVal['code'] ?? '',
        description: departmentVal['description'] ?? '',
        isAcademic: departmentVal['isAcademic'] ?? false,
      );
    } else if (departmentVal is String) {
      departmentStr = departmentVal;
    }
    
    final roleVal = json['role'];
    StaffRole? parsedRole;
    if (roleVal is Map) {
      parsedRole = StaffRole(
        id: roleVal['_id'] ?? '',
        name: roleVal['name'] ?? '',
        code: roleVal['code'] ?? '',
        description: roleVal['description'] ?? '',
        permissions: (roleVal['permissions'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
      );
    }

    return StaffModel(
      id: json['_id'] ?? '',
      schoolId: json['school'] ?? '',
      userId: userId,

      firstName: firstName,
      lastName: lastName,
      gender: json['gender'] ?? '',

      dob: _parseDateTime(json['dob']),
      phone: phone,
      email: email,

      employeeCode: employeeCode,
      joiningDate: _parseDateTime(json['joiningDate']),

      designation: designationStr,
      department: departmentStr,
      employmentType: json['employmentType'] ?? '',
      isActive: json['isActive'] ?? true,

      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),

      roleId: json['role']?['_id'] ?? '',
      role: json['role']?['name'] ?? '',
      
      userData: parsedUser,
      roleData: parsedRole,
      departmentData: parsedDepartment,
      designationData: parsedDesignation,
    );
  }

  /// Optional: Convert Model → Entity (useful if you don't extend)
  Staff toEntity() {
    return Staff(
      id: id,
      schoolId: schoolId,
      userId: userId,
      firstName: firstName,
      lastName: lastName,
      gender: gender,
      dob: dob,
      phone: phone,
      email: email,
      employeeCode: employeeCode,
      joiningDate: joiningDate,
      designation: designation,
      department: department,
      employmentType: employmentType,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
      roleId: roleId,
      role: role,
      userData: userData,
      roleData: roleData,
      departmentData: departmentData,
      designationData: designationData,
    );
  }
}