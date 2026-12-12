// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_designation_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(GetDesignationController)
final getDesignationControllerProvider = GetDesignationControllerProvider._();

final class GetDesignationControllerProvider
    extends
        $AsyncNotifierProvider<GetDesignationController, List<Designation>> {
  GetDesignationControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getDesignationControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getDesignationControllerHash();

  @$internal
  @override
  GetDesignationController create() => GetDesignationController();
}

String _$getDesignationControllerHash() =>
    r'76f39649f74f69e10f9aceb07e6871b719f731e8';

abstract class _$GetDesignationController
    extends $AsyncNotifier<List<Designation>> {
  FutureOr<List<Designation>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<Designation>>, List<Designation>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Designation>>, List<Designation>>,
              AsyncValue<List<Designation>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
