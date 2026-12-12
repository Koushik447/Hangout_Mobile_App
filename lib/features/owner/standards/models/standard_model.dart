class StandardModel {
  final String? id;
  final String? school;
  final String? name;
  final int? displayOrder;
  final List<SectionModel>? sections;
  final String? description;
  final bool? isActive;
  final String? createdBy;
  final String? createdAt;
  final String? updatedAt;
  final bool? hasSections;
  final int? activeSectionsCount;

  StandardModel({
    this.id,
    this.school,
    this.name,
    this.displayOrder,
    this.sections,
    this.description,
    this.isActive,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.hasSections,
    this.activeSectionsCount,
  });

  factory StandardModel.fromJson(Map<String, dynamic> json) {
    return StandardModel(
      id: json['_id'] ?? json['id'],
      school: json['school'],
      name: json['name'],
      displayOrder: json['displayOrder'],
      sections: json['sections'] != null
          ? (json['sections'] as List)
              .map((e) => SectionModel.fromJson(e))
              .toList()
          : null,
      description: json['description'],
      isActive: json['isActive'],
      createdBy: json['createdBy'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      hasSections: json['hasSections'],
      activeSectionsCount: json['activeSectionsCount'],
    );
  }
}

class SectionModel {
  final String? id;
  final String? name;
  final String? classTeacher;
  final List<String>? coClassTeachers;
  final int? capacity;
  final bool? isActive;

  SectionModel({
    this.id,
    this.name,
    this.classTeacher,
    this.coClassTeachers,
    this.capacity,
    this.isActive,
  });

  factory SectionModel.fromJson(Map<String, dynamic> json) {
    return SectionModel(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      classTeacher: json['classTeacher'],
      coClassTeachers: json['coClassTeachers'] != null
          ? List<String>.from(json['coClassTeachers'])
          : null,
      capacity: json['capacity'],
      isActive: json['isActive'],
    );
  }
}
