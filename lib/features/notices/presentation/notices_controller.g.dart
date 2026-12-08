// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Loads notices and keeps read state optimistic.
///
/// The model has two parts:
/// * `confirmed`: what the server last said;
/// * `pending`: id → the read value the user wants, plus the operation that
///   owns it.
///
/// Starting a save adds a pending entry, so the UI changes at once. Success
/// writes it into `confirmed`. Failure removes only that operation's entries,
/// and the confirmed value shows again by itself. No list snapshot is ever
/// restored, so a failure can't wipe out other changes made meanwhile.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Loads notices and keeps read state optimistic.
///
/// The model has two parts:
/// * `confirmed`: what the server last said;
/// * `pending`: id → the read value the user wants, plus the operation that
///   owns it.
///
/// Starting a save adds a pending entry, so the UI changes at once. Success
/// writes it into `confirmed`. Failure removes only that operation's entries,
/// and the confirmed value shows again by itself. No list snapshot is ever
/// restored, so a failure can't wipe out other changes made meanwhile.
final class NoticesControllerProvider
    extends $NotifierProvider<NoticesController, NoticesState> {
  /// Loads notices and keeps read state optimistic.
  ///
  /// The model has two parts:
  /// * `confirmed`: what the server last said;
  /// * `pending`: id → the read value the user wants, plus the operation that
  ///   owns it.
  ///
  /// Starting a save adds a pending entry, so the UI changes at once. Success
  /// writes it into `confirmed`. Failure removes only that operation's entries,
  /// and the confirmed value shows again by itself. No list snapshot is ever
  /// restored, so a failure can't wipe out other changes made meanwhile.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesState>(value),
    );
  }
}

String _$noticesControllerHash() => r'cd000779fe06353f9ae8852e6ef320cdccb3bb90';

/// Loads notices and keeps read state optimistic.
///
/// The model has two parts:
/// * `confirmed`: what the server last said;
/// * `pending`: id → the read value the user wants, plus the operation that
///   owns it.
///
/// Starting a save adds a pending entry, so the UI changes at once. Success
/// writes it into `confirmed`. Failure removes only that operation's entries,
/// and the confirmed value shows again by itself. No list snapshot is ever
/// restored, so a failure can't wipe out other changes made meanwhile.

abstract class _$NoticesController extends $Notifier<NoticesState> {
  NoticesState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticesState, NoticesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticesState, NoticesState>,
              NoticesState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
