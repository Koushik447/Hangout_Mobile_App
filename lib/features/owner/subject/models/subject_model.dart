class SubjectModel {
  final String? id;
  final String? school;
  final String? name;
  final String? code;
  final String? type;
  final bool? isActive;
  final String? createdBy;
  final String? createdAt;
  final String? updatedAt;
  final int? v;

  SubjectModel({
    this.id,
    this.school,
    this.name,
    this.code,
    this.type,
    this.isActive,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: json['_id'] ?? json['id'],
      school: json['school'],
      name: json['name'],
      code: json['code'],
      type: json['type'],
      isActive: json['isActive'],
      createdBy: json['createdBy'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      v: json['__v'],
    );
  }
}
