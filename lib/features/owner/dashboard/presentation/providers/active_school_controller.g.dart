// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_school_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ActiveSchoolController)
final activeSchoolControllerProvider = ActiveSchoolControllerProvider._();

final class ActiveSchoolControllerProvider
    extends $NotifierProvider<ActiveSchoolController, SchoolEntity?> {
  ActiveSchoolControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeSchoolControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeSchoolControllerHash();

  @$internal
  @override
  ActiveSchoolController create() => ActiveSchoolController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SchoolEntity? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SchoolEntity?>(value),
    );
  }
}

String _$activeSchoolControllerHash() =>
    r'275131a7280e40c239bdd0244faa7d7d752709fa';

abstract class _$ActiveSchoolController extends $Notifier<SchoolEntity?> {
  SchoolEntity? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<SchoolEntity?, SchoolEntity?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SchoolEntity?, SchoolEntity?>,
              SchoolEntity?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
