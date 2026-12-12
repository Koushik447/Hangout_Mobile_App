import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../domain/entities/admission.dart';

final studentFormStateProvider = StateProvider<StudentRegistration>((ref) {
  return StudentRegistration(
    firstName: '',
    lastName: '',
    gender: 'Male',
    dateOfBirth: DateTime(2015, 1, 1),
    nationality: 'Indian',
    religion: '',
    caste: '',
    category: 'General',
    aadhaarNumber: '',

    // Initializing Address objects instead of Strings
    currentAddress: const Address(
      street: '',
      area: '',
      city: '',
      district: '',
      state: '',
      pincode: '',
    ),
    permanentAddress: const Address(
      street: '',
      area: '',
      city: '',
      district: '',
      state: '',
      pincode: '',
    ),

    sameAsCurrentAddress: true,
    parents: [
      ParentEntity(
        firstName: '',
        lastName: '',
        phone: '',
        gender: 'Male',
        relationship: 'Father',
        isPrimary: true,
        isEmergencyContact: true,
      ),
      ParentEntity(
        firstName: '',
        lastName: '',
        phone: '',
        gender: 'Female',
        relationship: 'Mother',
        isPrimary: false,
        isEmergencyContact: false,
      ),
    ], // Start with Father and Mother by default

    previousSchool: null,

    medicalInfo: MedicalInfo(
      bloodGroup: '',
      allergies: [],
      medicalConditions: [],
      specialEducationalNeeds: '',
      medicalNotes: '',
    ),

    admissionDate: DateTime.now(),
    admissionClass: '',
    currentStandard: '', // For the {{standardId}}
    academicYear: '',    // For the {{academicYearId}}
    photoUrl: '',
    birthCertificateNumber: '',
  );
});

// Inside your studentFormStateProvider file
extension StudentFormReset on StateController<StudentRegistration> {
  void reset() {
    state = StudentRegistration(
      firstName: '',
      lastName: '',
      gender: 'Male',
      dateOfBirth: DateTime(2015, 1, 1),
      nationality: 'Indian',
      religion: '',
      category: 'General',
      aadhaarNumber: '',
      currentAddress: const Address(), // Initialized Address object
      permanentAddress: const Address(),
      sameAsCurrentAddress: true,
      parents: [
        ParentEntity(
          firstName: '',
          lastName: '',
          phone: '',
          gender: 'Male',
          relationship: 'Father',
          isPrimary: true,
          isEmergencyContact: true,
        ),
        ParentEntity(
          firstName: '',
          lastName: '',
          phone: '',
          gender: 'Female',
          relationship: 'Mother',
          isPrimary: false,
          isEmergencyContact: false,
        ),
      ],
      previousSchool: null,
      medicalInfo: MedicalInfo(
        bloodGroup: '',
        allergies: [],
        medicalConditions: [],
        specialEducationalNeeds: '',
        medicalNotes: '',
      ),
      admissionDate: DateTime.now(),
      admissionClass: '',
      currentStandard: '',
      academicYear: '',
      photoUrl: '',
      birthCertificateNumber: '',
    );
  }
}