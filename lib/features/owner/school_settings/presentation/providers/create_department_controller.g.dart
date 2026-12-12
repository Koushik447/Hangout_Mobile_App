// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_department_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CreateDepartmentController)
final createDepartmentControllerProvider =
    CreateDepartmentControllerProvider._();

final class CreateDepartmentControllerProvider
    extends $AsyncNotifierProvider<CreateDepartmentController, void> {
  CreateDepartmentControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createDepartmentControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createDepartmentControllerHash();

  @$internal
  @override
  CreateDepartmentController create() => CreateDepartmentController();
}

String _$createDepartmentControllerHash() =>
    r'9d12a4841eec89aabb0edbb9b1c6ed4ccbaa0d4c';

abstract class _$CreateDepartmentController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
