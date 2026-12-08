import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fault_switch.g.dart';

/// One-shot failures for demos and reviews.
///
/// Turn on "fail next load" or "fail next save" and the mock API answers the
/// next matching call with HTTP 500, then switches the flag off again. Nothing
/// ever fails at random.
class FaultSwitch extends ChangeNotifier {
  bool _failNextLoad = false;
  bool _failNextSave = false;

  bool get failNextLoad => _failNextLoad;
  bool get failNextSave => _failNextSave;

  set failNextLoad(bool value) {
    _failNextLoad = value;
    notifyListeners();
  }

  set failNextSave(bool value) {
    _failNextSave = value;
    notifyListeners();
  }

  /// True once if a load failure was armed, then disarms it.
  bool takeLoadFault() {
    if (!_failNextLoad) return false;
    failNextLoad = false;
    return true;
  }

  /// True once if a save failure was armed, then disarms it.
  bool takeSaveFault() {
    if (!_failNextSave) return false;
    failNextSave = false;
    return true;
  }
}

/// Shared between the mock API (which reads it) and the debug sheet (which
/// flips it). Overridden in `main.dart` with the instance the API uses.
@Riverpod(keepAlive: true)
FaultSwitch faultSwitch(Ref ref) {
  final faults = FaultSwitch();
  ref.onDispose(faults.dispose);
  return faults;
}
