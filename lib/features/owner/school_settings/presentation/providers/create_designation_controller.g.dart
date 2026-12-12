// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_designation_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CreateDesignationController)
final createDesignationControllerProvider =
    CreateDesignationControllerProvider._();

final class CreateDesignationControllerProvider
    extends $AsyncNotifierProvider<CreateDesignationController, void> {
  CreateDesignationControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createDesignationControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createDesignationControllerHash();

  @$internal
  @override
  CreateDesignationController create() => CreateDesignationController();
}

String _$createDesignationControllerHash() =>
    r'00d40c07e8381558915ce5a529db6fdd66ffe55e';

abstract class _$CreateDesignationController extends $AsyncNotifier<void> {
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
