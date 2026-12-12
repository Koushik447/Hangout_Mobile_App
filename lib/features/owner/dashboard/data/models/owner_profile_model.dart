import '../../../../auth/data/models/owner_models.dart';
import '../../domain/entities/owner_profile.dart';
import './school_model.dart';

class OwnerProfileModel extends OwnerProfile {
  OwnerProfileModel({
    required super.user,
    required super.schools,
  });

  factory OwnerProfileModel.fromJson(Map<String, dynamic> json) {
    final user = OwnerModel.fromJson(json);

    final List<SchoolEntity> schoolList = [];

    if (json['schoolInfo'] != null) {
      for (var s in (json['schoolInfo'] as List)) {
        schoolList.add(SchoolModel.fromJson(s));
      }
    }

    return OwnerProfileModel(
      user: user,
      schools: schoolList,
    );
  }
}