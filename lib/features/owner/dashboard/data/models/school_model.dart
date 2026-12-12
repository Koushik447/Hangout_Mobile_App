import '../../domain/entities/owner_profile.dart';

class SchoolModel extends SchoolEntity {
  SchoolModel({
    required super.id,
    required super.name,
    required super.affiliation,
    required super.affiliationNumber,
    required super.medium,
    required super.schoolType,
    required super.classRangeStart,
    required super.classRangeEnd,
    required super.motto,
    required super.trustName,
    required super.establishmentDate,
    required super.phone,
    required super.email,
    required super.category,
    required super.curriculum,
    required super.isBranch,
    required super.parentSchool,
    required super.owner,
    required super.isVerified,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
    required super.address,
    required super.facilities,
  });

  factory SchoolModel.fromJson(Map<String, dynamic> json) {
    return SchoolModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      affiliation: json['affiliation'] ?? '',
      affiliationNumber: json['affiliationNumber'] ?? '',
      medium: json['medium'] ?? '',
      schoolType: json['schoolType'] ?? '',
      classRangeStart: json['classRangeStart'] ?? '',
      classRangeEnd: json['classRangeEnd'] ?? '',
      motto: json['motto'] ?? '',
      trustName: json['trustName'] ?? '',
      establishmentDate: DateTime.tryParse(json['establishmentDate'] ?? '') ?? DateTime.now(),
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      category: json['category'] ?? '',
      curriculum: json['curriculum'] ?? '',
      isBranch: json['isBranch'] ?? false,
      parentSchool: json['parentSchool'],
      owner: json['owner'] ?? '',
      isVerified: json['isVerified'] ?? false,
      isActive: json['isActive'] ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),

      address: AddressModel.fromJson(json['address'] ?? {}),
      facilities: FacilitiesModel.fromJson(json['facilities'] ?? {}),
    );
  }
}




// Address Model #############################################################################################################################

class AddressModel extends Address {
  AddressModel({
    required super.street,
    required super.area,
    required super.city,
    required super.district,
    required super.state,
    required super.pincode,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      street: json['street'] ?? '',
      area: json['area'] ?? '',
      city: json['city'] ?? '',
      district: json['district'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
    );
  }
}




// Facilities Model #############################################################################################################################

class FacilitiesModel extends Facilities {
  FacilitiesModel({
    required super.smartClassroom,
    required super.computerLab,
    required super.scienceLab,
    required super.library,
    required super.playground,
    required super.sportsFacilities,
    required super.cctv,
    required super.transport,
    required super.hostel,
  });

  factory FacilitiesModel.fromJson(Map<String, dynamic> json) {
    return FacilitiesModel(
      smartClassroom: json['smartClassroom'] ?? false,
      computerLab: json['computerLab'] ?? false,
      scienceLab: json['scienceLab'] ?? false,
      library: json['library'] ?? false,
      playground: json['playground'] ?? false,
      sportsFacilities: json['sportsFacilities'] ?? false,
      cctv: json['cctv'] ?? false,
      transport: json['transport'] ?? false,
      hostel: json['hostel'] ?? false,
    );
  }
}
