import '../../domain/entities/admission.dart';

class StudentRegistrationModel extends StudentRegistration {
  StudentRegistrationModel({
    required super.firstName,
    required super.lastName,
    required super.gender,
    required super.dateOfBirth,
    required super.nationality,
    required super.religion,
    super.caste,
    required super.category,
    super.aadhaarNumber,
    super.birthCertificateNumber,
    required super.currentAddress,
    required super.permanentAddress,
    required super.sameAsCurrentAddress,
    required super.parents,
    super.previousSchool,
    required super.medicalInfo,
    required super.admissionDate,
    required super.admissionClass,
    super.currentStandard,
    super.academicYear,
    super.photoUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      "firstName": firstName,
      "lastName": lastName,
      "gender": gender,
      "dateOfBirth": dateOfBirth.toIso8601String().split('T')[0],
      "nationality": nationality,
      "religion": religion,
      "category": category,
      "aadhaarNumber": aadhaarNumber,
      "birthCertificateNumber": birthCertificateNumber,
      "currentAddress": {
        "street": currentAddress.street,
        "area": currentAddress.area,
        "city": currentAddress.city,
        "district": currentAddress.district,
        "state": currentAddress.state,
        "pincode": currentAddress.pincode,
        "homePhone": currentAddress.homePhone,
      },
      "permanentAddress": {
        "street": permanentAddress.street,
        "area": permanentAddress.area,
        "city": permanentAddress.city,
        "district": permanentAddress.district,
        "state": permanentAddress.state,
        "pincode": permanentAddress.pincode,
        "homePhone": permanentAddress.homePhone,
      },
      "sameAsCurrentAddress": sameAsCurrentAddress,
      "parents": parents.map((p) => {
        "parentId": p.parentId,
        "firstName": p.firstName,
        "lastName": p.lastName,
        "phone": p.phone,
        "gender": p.gender,
        "education": p.education,
        "occupation": p.occupation,
        "email": p.email,
        "aadhaarNumber": p.aadhaarNumber,
        "annualIncome": p.annualIncome,
        "relationship": p.relationship,
        "isPrimary": p.isPrimary,
        "isEmergencyContact": p.isEmergencyContact,
      }).toList(),
      "previousSchool": previousSchool != null ? {
        "name": previousSchool!.name,
        "address": previousSchool!.address,
        "board": previousSchool!.board,
        "lastClassAttended": previousSchool!.lastClassAttended,
        "yearOfPassing": previousSchool!.yearOfPassing,
        "reasonForLeaving": previousSchool!.reasonForLeaving,
        "tcNumber": previousSchool!.tcNumber,
        "tcDate": previousSchool!.tcDate,
      } : null,
      "medicalInfo": {
        "bloodGroup": medicalInfo.bloodGroup,
        "allergies": medicalInfo.allergies ?? [],
        "medicalConditions": medicalInfo.medicalConditions ?? [],
        "specialEducationalNeeds": medicalInfo.specialEducationalNeeds ?? "None",
        "medicalNotes": medicalInfo.medicalNotes,
      },
      "admissionDate": admissionDate.toIso8601String().split('T')[0],
      "admissionClass": admissionClass,
      "currentStandard": currentStandard,
      "academicYear": academicYear,
      "photoUrl": photoUrl,
    };
  }

  factory StudentRegistrationModel.fromJson(Map<String, dynamic> json) {
    return StudentRegistrationModel(
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      gender: json['gender'] ?? '',
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      nationality: json['nationality'] ?? '',
      religion: json['religion'] ?? '',
      caste: json['caste'],
      category: json['category'] ?? '',
      aadhaarNumber: json['aadhaarNumber'],
      birthCertificateNumber: json['birthCertificateNumber'],

      // ✅ Address mapping
      currentAddress: Address(
        street: json['currentAddress']?['street'] ?? '',
        area: json['currentAddress']?['area'] ?? '',
        city: json['currentAddress']?['city'] ?? '',
        district: json['currentAddress']?['district'] ?? '',
        state: json['currentAddress']?['state'] ?? '',
        pincode: json['currentAddress']?['pincode'] ?? '',
        homePhone: json['currentAddress']?['homePhone'],
      ),

      permanentAddress: Address(
        street: json['permanentAddress']?['street'] ?? '',
        area: json['permanentAddress']?['area'] ?? '',
        city: json['permanentAddress']?['city'] ?? '',
        district: json['permanentAddress']?['district'] ?? '',
        state: json['permanentAddress']?['state'] ?? '',
        pincode: json['permanentAddress']?['pincode'] ?? '',
        homePhone: json['permanentAddress']?['homePhone'],
      ),

      sameAsCurrentAddress: json['sameAsCurrentAddress'] ?? true,

      // ✅ Parents (IMPORTANT: nested structure fix)
      parents: (json['parents'] as List<dynamic>? ?? [])
          .map((p) {
        final parentData = p['parent'] ?? {};

        return ParentEntity(
          parentId: parentData['_id'] ?? parentData['id'],
          firstName: parentData['firstName'] ?? '',
          lastName: parentData['lastName'] ?? '',
          phone: parentData['phone'] ?? '',
          gender: '', // ❗ Not provided in response
          education: '',
          occupation: '',
          email: '',
          aadhaarNumber: '',
          annualIncome: '',
          relationship: p['relationship'] ?? '',
          isPrimary: p['isPrimary'] ?? false,
          isEmergencyContact: p['isEmergencyContact'] ?? false,
        );
      })
          .toList(),

      // ✅ Transfer

      // ✅ Previous School
      previousSchool: json['previousSchool'] != null
          ? PreviousSchool(
        name: json['previousSchool']['name'] ?? '',
        address: json['previousSchool']['address'] ?? '',
        board: json['previousSchool']['board'] ?? '',
        lastClassAttended:
        json['previousSchool']['lastClassAttended'] ?? '',
        yearOfPassing: json['previousSchool']['yearOfPassing'] ?? '',
        reasonForLeaving:
        json['previousSchool']['reasonForLeaving'] ?? '',
        tcNumber: json['previousSchool']['tcNumber'] ?? '',
        tcDate: '',
      )
          : null,

      // ✅ Medical Info
      medicalInfo: MedicalInfo(
        bloodGroup: json['medicalInfo']?['bloodGroup'] ?? '',
        allergies: List<String>.from(
            json['medicalInfo']?['allergies'] ?? []),
        medicalConditions: List<String>.from(
            json['medicalInfo']?['medicalConditions'] ?? []),
        specialEducationalNeeds:
        json['medicalInfo']?['specialEducationalNeeds'] ?? '',
        medicalNotes: json['medicalInfo']?['medicalNotes'],
      ),

      admissionDate: DateTime.parse(json['admissionDate']),
      admissionClass: json['admissionClass'] ?? '',

      currentStandard: json['currentStandard'],
      academicYear: json['academicYear'],
      photoUrl: json['photoUrl'],
    );
  }

  factory StudentRegistrationModel.fromEntity(StudentRegistration student) {
    return StudentRegistrationModel(
      firstName: student.firstName,
      lastName: student.lastName,
      gender: student.gender,
      dateOfBirth: student.dateOfBirth,
      nationality: student.nationality,
      religion: student.religion,
      caste: student.caste,
      category: student.category,
      aadhaarNumber: student.aadhaarNumber,
      birthCertificateNumber: student.birthCertificateNumber,
      currentAddress: student.currentAddress,
      permanentAddress: student.permanentAddress,
      sameAsCurrentAddress: student.sameAsCurrentAddress,
      parents: student.parents,
      previousSchool: student.previousSchool,
      medicalInfo: student.medicalInfo,
      admissionDate: student.admissionDate,
      admissionClass: student.admissionClass,
      currentStandard: student.currentStandard,
      academicYear: student.academicYear,
      photoUrl: student.photoUrl,
    );
  }
}