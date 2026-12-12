class Department {
  final String id;
  final String school;
  final String name;
  final String description;
  final String code;
  final bool isAcademic;
  final bool isDefault;
  final bool isActive;

  Department({
    this.id = '',
    required this.school,
    required this.name,
    required this.description,
    required this.code,
    required this.isAcademic,
    required this.isDefault,
    required this.isActive,
  });

}
