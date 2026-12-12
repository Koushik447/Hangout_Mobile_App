// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_roles_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(GetRolesController)
final getRolesControllerProvider = GetRolesControllerProvider._();

final class GetRolesControllerProvider
    extends $AsyncNotifierProvider<GetRolesController, List<Role>> {
  GetRolesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getRolesControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getRolesControllerHash();

  @$internal
  @override
  GetRolesController create() => GetRolesController();
}

String _$getRolesControllerHash() =>
    r'b3c3a63d9b33cefc45090f44a9679b7198eff694';

abstract class _$GetRolesController extends $AsyncNotifier<List<Role>> {
  FutureOr<List<Role>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Role>>, List<Role>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Role>>, List<Role>>,
              AsyncValue<List<Role>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
