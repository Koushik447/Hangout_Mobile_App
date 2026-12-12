import '../../../../auth/domain/entities/owner.dart';

class OwnerProfile {
  final Owner user;
  final List<SchoolEntity> schools;

  OwnerProfile({
    required this.user,
    required this.schools,
  });
}

class SchoolEntity {
  final String id;
  final String name;
  final String affiliation;
  final String affiliationNumber;
  final String medium;
  final String schoolType;
  final String classRangeStart;
  final String classRangeEnd;
  final String motto;
  final String trustName;
  final DateTime establishmentDate;
  final String phone;
  final String email;
  final String category;
  final String curriculum;
  final bool isBranch;
  final String? parentSchool;
  final String owner;
  final bool isVerified;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  final Address address;
  final Facilities facilities;

  SchoolEntity({
    required this.id,
    required this.name,
    required this.affiliation,
    required this.affiliationNumber,
    required this.medium,
    required this.schoolType,
    required this.classRangeStart,
    required this.classRangeEnd,
    required this.motto,
    required this.trustName,
    required this.establishmentDate,
    required this.phone,
    required this.email,
    required this.category,
    required this.curriculum,
    required this.isBranch,
    this.parentSchool,
    required this.owner,
    required this.isVerified,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.address,
    required this.facilities,
  });
}

class Address {
  final String street;
  final String area;
  final String city;
  final String district;
  final String state;
  final String pincode;

  Address({
    required this.street,
    required this.area,
    required this.city,
    required this.district,
    required this.state,
    required this.pincode,
  });
}

class Facilities {
  final bool smartClassroom;
  final bool computerLab;
  final bool scienceLab;
  final bool library;
  final bool playground;
  final bool sportsFacilities;
  final bool cctv;
  final bool transport;
  final bool hostel;

  Facilities({
    required this.smartClassroom,
    required this.computerLab,
    required this.scienceLab,
    required this.library,
    required this.playground,
    required this.sportsFacilities,
    required this.cctv,
    required this.transport,
    required this.hostel,
  });
}