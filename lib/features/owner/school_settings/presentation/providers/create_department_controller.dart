import 'dart:async';

import 'package:acadion_mobile_app/features/owner/school_settings/di/department_di.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/department.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/usecases/create_department_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'create_department_controller.g.dart';


@riverpod
class CreateDepartmentController extends _$CreateDepartmentController{

  CreateDepartmentUsecase get createDepartmentUsecase => ref.read(createDepartmentUsecaseProvider);
  @override
  FutureOr<void> build() {}

  Future<void> createDepartment(Department department) async {
    state = const AsyncValue.loading();
    try{
      final response = await createDepartmentUsecase.call(department);
      if(response.success){
        state =  AsyncValue.data(null);
      }else{
        state = AsyncValue.error(response.message, StackTrace.current);
      }
    }catch(e,s){
      state = AsyncValue.error(e,s);
    }
  }

}