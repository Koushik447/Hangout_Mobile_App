
import 'package:acadion_mobile_app/features/owner/staff_manager/domain/entities/staff_create.dart';

class StaffCreateModel extends StaffCreate {
  const StaffCreateModel({
    required super.schoolId,
    required super.firstName,
    required super.lastName,
    required super.gender,
    required super.dob,
    required super.phone,
    required super.email,
    required super.joiningDate,
    required super.designation,
    required super.department,
    required super.employmentType,
    required super.roleId,
  });

  /// Model → JSON
  Map<String, dynamic> toJson() {
    return {
      'school': schoolId,

      'firstName': firstName,
      'lastName': lastName,
      'gender': gender,
      'dob': dob.toIso8601String(),

      'phone': phone,
      'email': email,

      'joiningDate': joiningDate.toIso8601String(),

      'designation': designation,
      'department': department,
      'employmentType': employmentType,
      'roleId': roleId,
    };
  }

  StaffCreate toEntity() {
    return StaffCreate(
      schoolId: schoolId,
      firstName: firstName,
      lastName: lastName,
      gender: gender,
      dob: dob,
      phone: phone,
      email: email,
      joiningDate: joiningDate,
      designation: designation,
      department: department,
      employmentType: employmentType,
      roleId: roleId,
    );
  }
}