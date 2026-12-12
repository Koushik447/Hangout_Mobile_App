
import '../../../../../core/api/api_response.dart';
import '../../data/models/admission_model.dart';
import '../entities/admission.dart';

abstract class IStudentManagerRepo {
  Future<ApiResponse<StudentRegistration>> createStudent(StudentRegistrationModel student);

}