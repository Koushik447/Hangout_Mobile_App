import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/student_manager/data/models/admission_model.dart';

import 'package:acadion_mobile_app/features/owner/student_manager/domain/entities/admission.dart';

import '../../../../../core/helper/log.dart';
import '../../domain/i_repos/i_student_manager_repo.dart';
import '../datasources/student_manager_remote_datasource.dart';

class StudentManagerRepoImpl implements IStudentManagerRepo {
  final IStudentManagerRemoteDatasource _remoteDatasource;

  StudentManagerRepoImpl(this._remoteDatasource);

  @override
  Future<ApiResponse<StudentRegistration>> createStudent(
    StudentRegistrationModel student,
  ) async {
    try {
      final response = await _remoteDatasource.createStudent(student.toJson());
      final data = response.data;
      if (data['status']) {
        return ApiResponse.success(
          data,
          mapper: (resultList) =>
              StudentRegistrationModel.fromJson(resultList[0]),
        );
      } else {
        return ApiResponse.error(data['message'] ?? "Failed to create student");
      }
    } catch (e, s) {
      Log.e("Failed to create student", error: e, stackTrace: s);
      rethrow;
    }
  }
}
