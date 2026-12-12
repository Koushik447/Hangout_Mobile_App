class StaffUser {
  final String id;
  final String userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String accountType;

  const StaffUser({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.accountType,
  });
}

class StaffRole {
  final String id;
  final String name;
  final String code;
  final String description;
  final List<String> permissions;

  const StaffRole({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.permissions,
  });
}

class StaffDepartment {
  final String id;
  final String name;
  final String code;
  final String description;
  final bool isAcademic;

  const StaffDepartment({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.isAcademic,
  });
}

class StaffDesignation {
  final String id;
  final String name;
  final String code;
  final String description;
  final bool isTeachingStaff;

  const StaffDesignation({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.isTeachingStaff,
  });
}

class Staff {
  final String id;
  final String schoolId;
  final String userId;


  final String firstName;
  final String lastName;
  final String gender;
  final DateTime dob;

  final String phone;
  final String email;

  final String employeeCode;
  final DateTime joiningDate;

  final String designation;
  final String department;
  final String employmentType;
  final bool isActive;

  final DateTime createdAt;
  final DateTime updatedAt;

  final String roleId;
  final String role;

  final StaffUser? userData;
  final StaffRole? roleData;
  final StaffDepartment? departmentData;
  final StaffDesignation? designationData;

  const Staff({
    required this.id,
    required this.schoolId,
    required this.userId,

    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.dob,
    required this.phone,
    required this.email,
    required this.employeeCode,
    required this.joiningDate,
    required this.designation,
    required this.department,
    required this.employmentType,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.roleId,
    required this.role,
    this.userData,
    this.roleData,
    this.departmentData,
    this.designationData,
  });

  String get fullName => '$firstName $lastName';
}