import 'package:flutter/material.dart';
import 'package:installed_apps/app_info.dart';
import 'package:installed_apps/installed_apps.dart';
import '../../core/theme_engine/spring_physics.dart';

class AppLaunchAnimator {
  static Future<void> launchWithIosTransition({
    required BuildContext context,
    required AppInfo app,
    required Offset iconOrigin,
    required double iconSize,
    required double cornerRadius,
    required double stiffness,
    required double damping,
  }) async {
    final navigator = Navigator.of(context);

    navigator.push(
      PageRouteBuilder(
        opaque: false,
        transitionDuration: const Duration(milliseconds: 340),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (ctx, animation, secondaryAnimation) {
          return _AppLaunchZoomLayer(
            app: app,
            origin: iconOrigin,
            iconSize: iconSize,
            cornerRadius: cornerRadius,
            animation: animation,
            stiffness: stiffness,
            damping: damping,
          );
        },
      ),
    );

    await Future.delayed(const Duration(milliseconds: 160));
    InstalledApps.startApp(app.packageName);

    await Future.delayed(const Duration(milliseconds: 450));
    if (navigator.canPop()) {
      navigator.pop();
    }
  }
}

class _AppLaunchZoomLayer extends StatelessWidget {
  final AppInfo app;
  final Offset origin;
  final double iconSize;
  final double cornerRadius;
  final Animation<double> animation;
  final double stiffness;
  final double damping;

  const _AppLaunchZoomLayer({
    required this.app,
    required this.origin,
    required this.iconSize,
    required this.cornerRadius,
    required this.animation,
    required this.stiffness,
    required this.damping,
  });

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    final curved = CurvedAnimation(
      parent: animation,
      curve: IosSpringCurve(stiffness: stiffness, damping: damping),
    );

    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        final t = curved.value.clamp(0.0, 1.0);
        final left = origin.dx * (1.0 - t);
        final top = origin.dy * (1.0 - t);
        final width = iconSize + (screen.width - iconSize) * t;
        final height = iconSize + (screen.height - iconSize) * t;
        final radius = cornerRadius + (38.0 - cornerRadius) * t;

        return Stack(
          children: [
            Positioned(
              left: left,
              top: top,
              width: width,
              height: height,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: Container(
                  color: const Color(0xFF1C1C1E),
                  child: Center(
                    child: Opacity(
                      opacity: (1.0 - t * 1.4).clamp(0.0, 1.0),
                      child: app.icon != null
                          ? Image.memory(
                              app.icon!,
                              width: iconSize,
                              height: iconSize,
                              fit: BoxFit.cover,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
