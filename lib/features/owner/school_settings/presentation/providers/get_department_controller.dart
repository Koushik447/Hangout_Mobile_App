
import 'dart:async';

import 'package:acadion_mobile_app/features/owner/school_settings/di/department_di.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/department.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/usecases/get_department_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final getDepartmentProvider = AsyncNotifierProvider<GetDepartmentController, List<Department>>(GetDepartmentController.new);

class GetDepartmentController extends AsyncNotifier<List<Department>>{

  GetDepartmentUsecase get getDepartment => ref.read(getDepartmentUsecaseProvider);

  @override
  FutureOr<List<Department>> build() async{
    final response = await getDepartment.call("");
    if(!response.success) throw Exception(response.message);
    return response.data ?? [];
  }

  void refresh(){
    ref.invalidateSelf();
  }

}