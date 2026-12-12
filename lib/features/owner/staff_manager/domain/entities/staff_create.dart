class StaffCreate {
  final String schoolId;


  final String firstName;
  final String lastName;
  final String gender;
  final DateTime dob;

  final String phone;
  final String email;

  final DateTime joiningDate;
  final String designation;
  final String department;
  final String employmentType;
  final String roleId;

  const StaffCreate({
    required this.schoolId,

    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.dob,
    required this.phone,
    required this.email,
    required this.joiningDate,
    required this.designation,
    required this.department,
    required this.employmentType,
    required this.roleId,
  });

  String get fullName => '$firstName $lastName';
}