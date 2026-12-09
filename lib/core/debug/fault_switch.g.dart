// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fault_switch.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One-shot failures for demos and reviews.
///
/// Turn on "fail next load" or "fail next save" and the mock API answers the
/// next matching call with HTTP 500, then switches the flag off again. Nothing
/// ever fails at random. The debug sheet watches this provider, so a toggle
/// visibly turns itself off once it has fired.

@ProviderFor(FaultSwitch)
final faultSwitchProvider = FaultSwitchProvider._();

/// One-shot failures for demos and reviews.
///
/// Turn on "fail next load" or "fail next save" and the mock API answers the
/// next matching call with HTTP 500, then switches the flag off again. Nothing
/// ever fails at random. The debug sheet watches this provider, so a toggle
/// visibly turns itself off once it has fired.
final class FaultSwitchProvider
    extends $NotifierProvider<FaultSwitch, FaultFlags> {
  /// One-shot failures for demos and reviews.
  ///
  /// Turn on "fail next load" or "fail next save" and the mock API answers the
  /// next matching call with HTTP 500, then switches the flag off again. Nothing
  /// ever fails at random. The debug sheet watches this provider, so a toggle
  /// visibly turns itself off once it has fired.
  FaultSwitchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'faultSwitchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$faultSwitchHash();

  @$internal
  @override
  FaultSwitch create() => FaultSwitch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FaultFlags value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FaultFlags>(value),
    );
  }
}

String _$faultSwitchHash() => r'8bf38ecc1bb37d07f7158fc5f334c0474836fa9f';

/// One-shot failures for demos and reviews.
///
/// Turn on "fail next load" or "fail next save" and the mock API answers the
/// next matching call with HTTP 500, then switches the flag off again. Nothing
/// ever fails at random. The debug sheet watches this provider, so a toggle
/// visibly turns itself off once it has fired.

abstract class _$FaultSwitch extends $Notifier<FaultFlags> {
  FaultFlags build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FaultFlags, FaultFlags>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FaultFlags, FaultFlags>,
              FaultFlags,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
