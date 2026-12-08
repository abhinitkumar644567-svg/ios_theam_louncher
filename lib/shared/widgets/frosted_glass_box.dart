import 'dart:ui';
import 'package:flutter/material.dart';

class FrostedGlassBox extends StatelessWidget {
  final Widget child;
  final double blurRadius;
  final double borderRadius;
  final Color? tintColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;

  const FrostedGlassBox({
    super.key,
    required this.child,
    this.blurRadius = 25.0,
    this.borderRadius = 24.0,
    this.tintColor,
    this.borderColor,
    this.padding,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurRadius, sigmaY: blurRadius),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: tintColor ?? Colors.black.withOpacity(0.28),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor ?? Colors.white.withOpacity(0.22),
              width: 1.0,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
