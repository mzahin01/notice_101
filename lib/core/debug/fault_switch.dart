import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fault_switch.g.dart';

/// The two debug toggles.
typedef FaultFlags = ({bool failNextLoad, bool failNextSave});

/// What the mock API asks before answering. Kept as a small interface so the
/// API doesn't depend on Riverpod.
abstract interface class FaultSource {
  /// True once if a load failure was armed, then disarms it.
  bool takeLoadFault();

  /// True once if a save failure was armed, then disarms it.
  bool takeSaveFault();
}

/// One-shot failures for demos and reviews.
///
/// Turn on "fail next load" or "fail next save" and the mock API answers the
/// next matching call with HTTP 500, then switches the flag off again. Nothing
/// ever fails at random. The debug sheet watches this provider, so a toggle
/// visibly turns itself off once it has fired.
@Riverpod(keepAlive: true)
class FaultSwitch extends _$FaultSwitch implements FaultSource {
  @override
  FaultFlags build() => (failNextLoad: false, failNextSave: false);

  void setFailNextLoad(bool value) =>
      state = (failNextLoad: value, failNextSave: state.failNextSave);

  void setFailNextSave(bool value) =>
      state = (failNextLoad: state.failNextLoad, failNextSave: value);

  @override
  bool takeLoadFault() {
    if (!state.failNextLoad) return false;
    setFailNextLoad(false);
    return true;
  }

  @override
  bool takeSaveFault() {
    if (!state.failNextSave) return false;
    setFailNextSave(false);
    return true;
  }
}
