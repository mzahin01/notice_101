// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fault_switch.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Shared between the mock API (which reads it) and the debug sheet (which
/// flips it). Overridden in `main.dart` with the instance the API uses.

@ProviderFor(faultSwitch)
final faultSwitchProvider = FaultSwitchProvider._();

/// Shared between the mock API (which reads it) and the debug sheet (which
/// flips it). Overridden in `main.dart` with the instance the API uses.

final class FaultSwitchProvider
    extends $FunctionalProvider<FaultSwitch, FaultSwitch, FaultSwitch>
    with $Provider<FaultSwitch> {
  /// Shared between the mock API (which reads it) and the debug sheet (which
  /// flips it). Overridden in `main.dart` with the instance the API uses.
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
  $ProviderElement<FaultSwitch> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FaultSwitch create(Ref ref) {
    return faultSwitch(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FaultSwitch value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FaultSwitch>(value),
    );
  }
}

String _$faultSwitchHash() => r'ee359a408ada2199b346395287eb0ab5611793ad';
