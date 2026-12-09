import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// A gesture that makes a finger the glass's own, so that nothing else acts
/// on it.
enum GlassGesture {
  /// The finger lifts without having been taken by anything.
  tap,

  /// The finger moves to the left or the right.
  horizontalDrag,

  /// The finger rests where it landed.
  longPress,
}

/// Follows a finger on glass, from the moment it lands.
///
/// A finger does one thing at a time. Glass in a list shares the finger with
/// the list, which wants it to scroll with, so the glass follows the finger
/// only until it lifts ([onUp]) or until something else takes it
/// ([onCancel]).
///
/// The gestures in [keeps] settle the finger as the glass's own. They are
/// the ones Flutter's own widgets keep: none for a button, a horizontal drag
/// for a slider, a long press as well for a segmented control.
class GlassTouch extends StatelessWidget {
  const GlassTouch({
    super.key,
    this.keeps = const {},
    this.onDown,
    this.onMove,
    this.onClaimed,
    this.onUp,
    this.onCancel,
    required this.child,
  });

  final Set<GlassGesture> keeps;

  /// A finger has landed. A second one is not followed while the first is
  /// still down.
  final ValueChanged<PointerDownEvent>? onDown;

  /// The finger has moved.
  final ValueChanged<PointerMoveEvent>? onMove;

  /// The finger is the glass's own from here on.
  final VoidCallback? onClaimed;

  /// The finger has lifted.
  final ValueChanged<PointerUpEvent>? onUp;

  /// Something else has taken the finger.
  final VoidCallback? onCancel;

  final Widget child;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    // The glass takes a touch wherever it lands, not only on a child that
    // would take it anyway.
    behavior: HitTestBehavior.opaque,
    gestures: {
      _FingerOnGlass: GestureRecognizerFactoryWithHandlers<_FingerOnGlass>(
        () => _FingerOnGlass(debugOwner: this),
        (finger) =>
            finger
              ..keeps = keeps
              ..onDown = onDown
              ..onMove = onMove
              ..onClaimed = onClaimed
              ..onUp = onUp
              ..onCancel = onCancel
              ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context),
      ),
    },
    child: child,
  );
}

/// Follows one finger, and settles with everything else under it whose
/// finger it is.
///
/// Flutter gives a finger to one thing only. Everything under the finger
/// hears of it, and the first to claim it has it: a list claims a finger
/// that moves the way the list scrolls, and this claims a finger that makes
/// one of the gestures in [keeps]. Flutter then calls [acceptGesture] on the
/// one that has the finger, and [rejectGesture] on all the others.
class _FingerOnGlass extends OneSequenceGestureRecognizer {
  _FingerOnGlass({super.debugOwner});

  Set<GlassGesture> keeps = const {};
  ValueChanged<PointerDownEvent>? onDown;
  ValueChanged<PointerMoveEvent>? onMove;
  VoidCallback? onClaimed;
  ValueChanged<PointerUpEvent>? onUp;
  VoidCallback? onCancel;

  /// The finger being followed, by the number Flutter knows it by. Null
  /// when there is none.
  int? _finger;
  Offset _landedAt = Offset.zero;
  bool _fingerIsOurs = false;
  Timer? _longPressTimer;

  @override
  String get debugDescription => 'finger on glass';

  // ---- The finger -----------------------------------------------------------

  /// One finger at a time: a second is not followed while the first is down.
  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      _finger == null && super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _finger = event.pointer;
    _landedAt = event.position;
    _fingerIsOurs = false;
    if (keeps.contains(GlassGesture.longPress)) {
      _longPressTimer = Timer(kLongPressTimeout, _claimFinger);
    }
    onDown?.call(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event.pointer != _finger) return;
    if (event is PointerMoveEvent) _fingerMoved(event);
    if (event is PointerUpEvent) _fingerLifted(event);
    if (event is PointerCancelEvent) _fingerTaken();
  }

  void _fingerMoved(PointerMoveEvent event) {
    onMove?.call(event);

    final moved = event.position - _landedAt;
    final touchSlop = computeHitSlop(event.kind, gestureSettings);
    final isDragging = moved.distance > touchSlop;
    final isDraggingHorizontally = moved.dx.abs() > touchSlop;

    if (isDragging) _longPressTimer?.cancel();
    if (isDraggingHorizontally && keeps.contains(GlassGesture.horizontalDrag)) {
      _claimFinger();
    }
  }

  void _fingerLifted(PointerUpEvent event) {
    if (keeps.contains(GlassGesture.tap)) _claimFinger();
    _stopFollowing();
    onUp?.call(event);
  }

  void _fingerTaken() {
    _stopFollowing();
    onCancel?.call();
  }

  // ---- Whose finger it is ---------------------------------------------------

  void _claimFinger() {
    if (!_fingerIsOurs) resolve(GestureDisposition.accepted);
  }

  /// Flutter has settled it: the finger is the glass's.
  @override
  void acceptGesture(int pointer) {
    if (pointer != _finger) return;
    _fingerIsOurs = true;
    _longPressTimer?.cancel();
    onClaimed?.call();
  }

  /// Flutter has settled it: the finger is something else's.
  @override
  void rejectGesture(int pointer) {
    if (pointer == _finger) _fingerTaken();
  }

  /// Forgets the finger, and leaves it to whatever else wants it.
  void _stopFollowing() {
    final finger = _finger;
    if (finger == null) return;
    _finger = null;
    _longPressTimer?.cancel();
    stopTrackingPointer(finger);
    resolve(GestureDisposition.rejected);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  void dispose() {
    _stopFollowing();
    super.dispose();
  }
}
