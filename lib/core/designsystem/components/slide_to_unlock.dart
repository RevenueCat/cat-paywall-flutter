import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../theme.dart';

/// The same states as RevenueCat's slide-to-unlock component for Compose.
enum SlideState { idle, loading, success, error }

@immutable
class HintTexts {
  const HintTexts({
    required this.idle,
    required this.loading,
    this.success,
    this.error,
  });

  final String idle;
  final String loading;

  /// Falls back to [loading].
  final String? success;

  /// Falls back to [loading].
  final String? error;
}

String hintText(SlideState state, HintTexts texts) => switch (state) {
  SlideState.idle => texts.idle,
  SlideState.loading => texts.loading,
  SlideState.success => texts.success ?? texts.loading,
  SlideState.error => texts.error ?? texts.loading,
};

// RevenueCat slide-to-unlock defaults.
const _trackColor = Color(0xFF111111);
const _progressColor = Color(0xFF11D483);
const _errorColor = Color(0xFFE53935);

const _trackHeight = 60.0;
const _knobSize = 48.0;
const _trackPadding = (_trackHeight - _knobSize) / 2;
const _completeThreshold = 0.9;
const _spring = SpringDescription(mass: 1, stiffness: 220, damping: 18);

/// A slide-to-confirm control. Only [SlideState.idle] is draggable; the other
/// states lock the knob at the end of the track and show their indicator, and
/// returning to idle springs it back.
class SlideToUnlock extends StatefulWidget {
  const SlideToUnlock({
    super.key,
    required this.state,
    required this.hintTexts,
    required this.onSlideCompleted,
  });

  final SlideState state;
  final HintTexts hintTexts;
  final VoidCallback onSlideCompleted;

  @override
  State<SlideToUnlock> createState() => _SlideToUnlockState();
}

class _SlideToUnlockState extends State<SlideToUnlock>
    with SingleTickerProviderStateMixin {
  // The knob's distance from the start of the track, in logical pixels.
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
  );
  double _maxOffset = 0;

  bool get _idle => widget.state == SlideState.idle;

  // A slider created in a non-idle state has never animated to the end.
  double get _displayedOffset =>
      _idle || _offset.isAnimating ? _offset.value : _maxOffset;

  @override
  void didUpdateWidget(SlideToUnlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasIdle = oldWidget.state == SlideState.idle;
    if (wasIdle == _idle) return;
    if (_idle) {
      // The knob showed at the end of the track while the state was locked.
      if (!_offset.isAnimating) _offset.value = _maxOffset;
      _springBack();
    } else {
      _offset.animateTo(
        _maxOffset,
        duration: const Duration(milliseconds: 160),
      );
    }
  }

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _springBack([double velocity = 0]) {
    _offset.animateWith(SpringSimulation(_spring, _offset.value, 0, velocity));
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_idle) return;
    _offset.value = (_offset.value + details.delta.dx).clamp(0, _maxOffset);
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_idle) return;
    if (_maxOffset > 0 && _offset.value >= _maxOffset * _completeThreshold) {
      _offset.animateTo(
        _maxOffset,
        duration: const Duration(milliseconds: 120),
      );
      widget.onSlideCompleted();
    } else {
      _springBack(details.velocity.pixelsPerSecond.dx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = hintText(widget.state, widget.hintTexts);
    return Semantics(
      button: true,
      enabled: _idle,
      label: label,
      // The screen reader activation stands in for the drag.
      onTap: _idle ? widget.onSlideCompleted : null,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _maxOffset = (constraints.maxWidth - _knobSize - _trackPadding * 2)
              .clamp(0, double.infinity);
          return AnimatedBuilder(
            animation: _offset,
            builder: (context, _) {
              final offset = _displayedOffset;
              final progress = _maxOffset == 0
                  ? 0.0
                  : (offset / _maxOffset).clamp(0.0, 1.0);
              final labelOpacity = _idle
                  ? (1 - progress / 0.6).clamp(0.0, 1.0)
                  : 1.0;
              return Container(
                height: _trackHeight,
                padding: const EdgeInsets.all(_trackPadding),
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  color: widget.state == SlideState.error
                      ? _errorColor
                      : Color.lerp(_trackColor, _progressColor, progress),
                ),
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Positioned.fill(
                      left: _knobSize,
                      right: _knobSize,
                      child: Center(
                        child: Opacity(
                          opacity: labelOpacity,
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: FixedColors.absoluteWhite,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(offset, 0),
                      child: GestureDetector(
                        key: const ValueKey('slide-to-unlock-knob'),
                        // Count the drag from the touch, not from where the
                        // gesture wins the arena, so the knob tracks the
                        // finger.
                        dragStartBehavior: DragStartBehavior.down,
                        onHorizontalDragUpdate: _onDragUpdate,
                        onHorizontalDragEnd: _onDragEnd,
                        child: _Knob(state: widget.state),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Knob extends StatelessWidget {
  const _Knob({required this.state});

  final SlideState state;

  @override
  Widget build(BuildContext context) => Container(
    width: _knobSize,
    height: _knobSize,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: FixedColors.absoluteWhite,
      shape: BoxShape.circle,
    ),
    child: switch (state) {
      SlideState.loading => const SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: FixedColors.absoluteBlack,
        ),
      ),
      SlideState.success => const Icon(
        Icons.check,
        color: FixedColors.absoluteBlack,
      ),
      SlideState.error => const Icon(
        Icons.close,
        color: FixedColors.absoluteBlack,
      ),
      SlideState.idle => const Icon(
        Icons.arrow_forward,
        color: FixedColors.absoluteBlack,
      ),
    },
  );
}
