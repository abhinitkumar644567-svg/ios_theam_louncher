import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

class IosSpringPhysics {
  static SpringDescription standardSpring({
    double stiffness = 380.0,
    double damping = 26.0,
  }) {
    return SpringDescription(
      mass: 1.0,
      stiffness: stiffness,
      damping: damping,
    );
  }

  static SpringSimulation createSimulation({
    required double start,
    required double end,
    double velocity = 0.0,
    double stiffness = 380.0,
    double damping = 26.0,
  }) {
    return SpringSimulation(
      standardSpring(stiffness: stiffness, damping: damping),
      start,
      end,
      velocity,
    );
  }

  // iOS जैसा बाउंसी पेज स्क्रॉलिंग Physics
  static ScrollPhysics get pageScrollPhysics => const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      );
}

// iOS 27 स्टाइल स्मूथ स्प्रिंग कर्व रैपर
class IosSpringCurve extends Curve {
  final double stiffness;
  final double damping;
  late final SpringSimulation _sim;

  IosSpringCurve({this.stiffness = 380.0, this.damping = 26.0}) {
    _sim = SpringSimulation(
      SpringDescription(mass: 1.0, stiffness: stiffness, damping: damping),
      0.0,
      1.0,
      0.0,
    );
  }

  @override
  double transformInternal(double t) {
    return _sim.x(t).clamp(0.0, 1.15);
  }
}
