import 'admission.dart';

class StudentInfo{
  final String firstName;
  final String lastName;
  final String gender;
  final String dateOfBirth;
  final String status;
  final List<ParentEntity> parents;
  final UserInfo userInfo;

  StudentInfo(
      this.firstName,
      this.lastName,
      this.gender,
      this.dateOfBirth,
      this.status,
      this.parents,
      this.userInfo
      );

  StudentInfo copyWith(
      String? firstName,
      String? lastName,
      String? gender,
      String? dateOfBirth,
      String? status,
      List<ParentEntity>? parents,
      UserInfo? userInfo
      ){
    return StudentInfo(
      firstName ?? this.firstName,
      lastName ?? this.lastName,
      gender ?? this.gender,
      dateOfBirth ?? this.dateOfBirth,
      status ?? this.status,
      parents ?? this.parents,
      userInfo ?? this.userInfo,
    );
  }
}

class UserInfo{
  final String userId;
  final String email;
  final String phoneNumber;

  UserInfo(this.userId, this.email, this.phoneNumber);

  UserInfo copyWith(String? userId, String? email, String? phoneNumber){
    return UserInfo(
      userId ?? this.userId,
      email ?? this.email,
      phoneNumber ?? this.phoneNumber,
    );
  }

}

class StandardInfo{
  final String id;
  final String name;
  final String description;
  final bool isActive;
  final bool hasSections;
  final SectionInfo sectionInfo;

  StandardInfo(this.id, this.name, this.description, this.isActive, this.hasSections, this.sectionInfo);

  StandardInfo copyWith(String? id, String? name, String? description, bool? isActive, bool? hasSections, SectionInfo? sectionInfo){
    return StandardInfo(
      id ?? this.id,
      name ?? this.name,
      description ?? this.description,
      isActive ?? this.isActive,
      hasSections ?? this.hasSections,
      sectionInfo ?? this.sectionInfo,
    );
  }
}

class SectionInfo{
  final String id;
  final String name;
  final String capacity;
  final bool isActive;

  SectionInfo(this.id, this.name, this.capacity, this.isActive);

  SectionInfo copyWith(String? id, String? name, String? capacity, bool? isActive){
    return SectionInfo(
      id ?? this.id,
      name ?? this.name,
      capacity ?? this.capacity,
      isActive ?? this.isActive,
    );
  }

}

