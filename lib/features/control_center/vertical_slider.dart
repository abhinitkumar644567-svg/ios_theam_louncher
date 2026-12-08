import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class IosVerticalSlider extends StatefulWidget {
  final double value;
  final IconData icon;
  final ValueChanged<double> onChanged;
  final double width;
  final double height;

  const IosVerticalSlider({
    super.key,
    required this.value,
    required this.icon,
    required this.onChanged,
    this.width = 68.0,
    this.height = 152.0,
  });

  @override
  State<IosVerticalSlider> createState() => _IosVerticalSliderState();
}

class _IosVerticalSliderState extends State<IosVerticalSlider> {
  double _stretchScaleY = 1.0;
  double _stretchScaleX = 1.0;

  void _handleDragUpdate(DragUpdateDetails details) {
    final delta = -details.delta.dy / widget.height;
    final rawNext = widget.value + delta;

    // सीमाओं पर iOS जैसा रबर-बैंड स्ट्रेच इफेक्ट
    double scaleY = 1.0;
    double scaleX = 1.0;
    if (rawNext > 1.0) {
      final over = (rawNext - 1.0).clamp(0.0, 0.25);
      scaleY = 1.0 + over * 0.25;
      scaleX = 1.0 - over * 0.12;
    } else if (rawNext < 0.0) {
      final under = (-rawNext).clamp(0.0, 0.25);
      scaleY = 1.0 + under * 0.25;
      scaleX = 1.0 - under * 0.12;
    }

    setState(() {
      _stretchScaleY = scaleY;
      _stretchScaleX = scaleX;
    });

    final clamped = rawNext.clamp(0.0, 1.0);
    if ((clamped == 1.0 && widget.value < 1.0) ||
        (clamped == 0.0 && widget.value > 0.0)) {
      HapticFeedback.lightImpact();
    }
    widget.onChanged(clamped);
  }

  void _resetStretch() {
    setState(() {
      _stretchScaleY = 1.0;
      _stretchScaleX = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final clampedVal = widget.value.clamp(0.0, 1.0);
    final isHigh = clampedVal > 0.35;

    return GestureDetector(
      onVerticalDragUpdate: _handleDragUpdate,
      onVerticalDragEnd: (_) => _resetStretch(),
      onVerticalDragCancel: _resetStretch,
      child: AnimatedScale(
        scale: 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: Transform.scale(
          scaleX: _stretchScaleX,
          scaleY: _stretchScaleY,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24.0),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
              child: Container(
                width: widget.width,
                height: widget.height,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.32),
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.18),
                    width: 1.0,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    FractionallySizedBox(
                      heightFactor: clampedVal,
                      widthFactor: 1.0,
                      child: Container(
                        color: Colors.white.withOpacity(0.92),
                      ),
                    ),
                    Positioned(
                      bottom: 18,
                      child: Icon(
                        widget.icon,
                        size: 26,
                        color: isHigh
                            ? Colors.black.withOpacity(0.75)
                            : Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
