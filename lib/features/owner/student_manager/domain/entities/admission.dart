class StudentRegistration {
  final String firstName;
  final String lastName;
  final String gender;
  final DateTime dateOfBirth;
  final String nationality;
  final String religion;
  final String? caste;
  final String category;
  final String? aadhaarNumber;
  final String? birthCertificateNumber;
  final Address currentAddress; // Updated from String
  final Address permanentAddress; // Updated from String
  final bool sameAsCurrentAddress;
  final List<ParentEntity> parents;
  final PreviousSchool? previousSchool;
  final MedicalInfo medicalInfo;
  final DateTime admissionDate;
  final String admissionClass;
  final String? currentStandard;
  final String? academicYear;
  final String? photoUrl;

  StudentRegistration({
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.dateOfBirth,
    required this.nationality,
    required this.religion,
    this.caste,
    required this.category,
    this.aadhaarNumber,
    this.birthCertificateNumber,
    required this.currentAddress,
    required this.permanentAddress,
    required this.sameAsCurrentAddress,
    required this.parents,
    this.previousSchool,
    required this.medicalInfo,
    required this.admissionDate,
    required this.admissionClass,
    this.currentStandard,
    this.academicYear,
    this.photoUrl,
  });

  StudentRegistration copyWith({
    String? firstName,
    String? lastName,
    String? gender,
    DateTime? dateOfBirth,
    String? nationality,
    String? religion,
    String? caste,
    String? category,
    String? aadhaarNumber,
    String? birthCertificateNumber,
    Address? currentAddress,
    Address? permanentAddress,
    bool? sameAsCurrentAddress,
    List<ParentEntity>? parents,
    PreviousSchool? previousSchool,
    MedicalInfo? medicalInfo,
    DateTime? admissionDate,
    String? admissionClass,
    String? currentStandard,
    String? academicYear,
    String? photoUrl,
  }) {
    return StudentRegistration(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      nationality: nationality ?? this.nationality,
      religion: religion ?? this.religion,
      caste: caste ?? this.caste,
      category: category ?? this.category,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      birthCertificateNumber: birthCertificateNumber ?? this.birthCertificateNumber,
      currentAddress: currentAddress ?? this.currentAddress,
      permanentAddress: permanentAddress ?? this.permanentAddress,
      sameAsCurrentAddress: sameAsCurrentAddress ?? this.sameAsCurrentAddress,
      parents: parents ?? this.parents,
      previousSchool: previousSchool ?? this.previousSchool,
      medicalInfo: medicalInfo ?? this.medicalInfo,
      admissionDate: admissionDate ?? this.admissionDate,
      admissionClass: admissionClass ?? this.admissionClass,
      currentStandard: currentStandard ?? this.currentStandard,
      academicYear: academicYear ?? this.academicYear,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}

class Address {
  final String street;
  final String area;
  final String city;
  final String district;
  final String state;
  final String pincode;
  final String? homePhone;

  const Address({
    this.street = '',
    this.area = '',
    this.city = '',
    this.district = '',
    this.state = '',
    this.pincode = '',
    this.homePhone,
  });

  Address copyWith({
    String? street,
    String? area,
    String? city,
    String? district,
    String? state,
    String? pincode,
    String? homePhone,
  }) {
    return Address(
      street: street ?? this.street,
      area: area ?? this.area,
      city: city ?? this.city,
      district: district ?? this.district,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      homePhone: homePhone ?? this.homePhone,
    );
  }
}

class ParentEntity {
  final String? parentId; // Added for payload match
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? gender;
  final String? education;
  final String? occupation;
  final String? email;
  final String? aadhaarNumber;
  final String? annualIncome;
  final String relationship;
  final bool isPrimary;
  final bool isEmergencyContact;

  ParentEntity({
    this.parentId,
    this.firstName,
    this.lastName,
    this.phone,
    this.gender,
    this.education,
    this.occupation,
    this.email,
    this.aadhaarNumber,
    this.annualIncome,
    required this.relationship,
    required this.isPrimary,
    required this.isEmergencyContact,
  });

  ParentEntity copyWith({
    String? parentId,
    String? firstName,
    String? lastName,
    String? phone,
    String? gender,
    String? education,
    String? occupation,
    String? email,
    String? aadhaarNumber,
    String? annualIncome,
    String? relationship,
    bool? isPrimary,
    bool? isEmergencyContact,
  }) {
    return ParentEntity(
      parentId: parentId ?? this.parentId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      education: education ?? this.education,
      occupation: occupation ?? this.occupation,
      email: email ?? this.email,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      annualIncome: annualIncome ?? this.annualIncome,
      relationship: relationship ?? this.relationship,
      isPrimary: isPrimary ?? this.isPrimary,
      isEmergencyContact: isEmergencyContact ?? this.isEmergencyContact,
    );
  }
}

class MedicalInfo {
  final String? bloodGroup;
  final List<String>? allergies;
  final List<String>? medicalConditions;
  final String? specialEducationalNeeds;
  final String? medicalNotes;

  MedicalInfo({
    this.bloodGroup,
    this.allergies,
    this.medicalConditions,
    this.specialEducationalNeeds,
    this.medicalNotes,
  });

  MedicalInfo copyWith({
    String? bloodGroup,
    List<String>? allergies,
    List<String>? conditions,
    String? specialEducationalNeeds,
    String? medicalNotes,
  }) {
    return MedicalInfo(
      bloodGroup: bloodGroup ?? this.bloodGroup,
      allergies: allergies ?? this.allergies,
      medicalConditions: conditions ?? this.medicalConditions,
      specialEducationalNeeds: specialEducationalNeeds ?? this.specialEducationalNeeds,
      medicalNotes: medicalNotes ?? this.medicalNotes,
    );
  }
}

class PreviousSchool {
  final String? name;
  final String? address;
  final String? board;
  final String? lastClassAttended;
  final String? yearOfPassing;
  final String? reasonForLeaving;
  final String? tcNumber;
  final String? tcDate;

  PreviousSchool({
    this.name,
    this.address,
    this.board,
    this.lastClassAttended,
    this.yearOfPassing,
    this.reasonForLeaving,
    this.tcNumber,
    this.tcDate,
  });

  PreviousSchool copyWith({
    String? name,
    String? address,
    String? board,
    String? lastClassAttended,
    String? yearOfPassing,
    String? reasonForLeaving,
    String? tcNumber,
    String? tcDate,
  }) {
    return PreviousSchool(
      name: name ?? this.name,
      address: address ?? this.address,
      board: board ?? this.board,
      lastClassAttended: lastClassAttended ?? this.lastClassAttended,
      yearOfPassing: yearOfPassing ?? this.yearOfPassing,
      reasonForLeaving: reasonForLeaving ?? this.reasonForLeaving,
      tcNumber: tcNumber ?? this.tcNumber,
      tcDate: tcDate ?? this.tcDate,
    );
  }
}