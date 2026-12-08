import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:installed_apps/app_info.dart';
import '../../core/theme_engine/theme_model.dart';
import '../../shared/widgets/frosted_glass_box.dart';

class IosDockBar extends StatelessWidget {
  final List<AppInfo> dockApps;
  final IosThemeModel theme;
  final bool isJiggleMode;
  final void Function(AppInfo app, Offset globalPos) onAppTap;
  final VoidCallback onLongPressDock;

  const IosDockBar({
    super.key,
    required this.dockApps,
    required this.theme,
    required this.isJiggleMode,
    required this.onAppTap,
    required this.onLongPressDock,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: GestureDetector(
        onLongPress: () {
          HapticFeedback.mediumImpact();
          onLongPressDock();
        },
        child: FrostedGlassBox(
          height: theme.iconSize + 30,
          borderRadius: 32,
          blurRadius: theme.dockBlurRadius,
          tintColor: theme.glassTintColor,
          borderColor: theme.glassBorderColor,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: dockApps.take(4).map((app) {
              return _DockIconTile(
                app: app,
                theme: theme,
                isJiggleMode: isJiggleMode,
                onTap: onAppTap,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _DockIconTile extends StatefulWidget {
  final AppInfo app;
  final IosThemeModel theme;
  final bool isJiggleMode;
  final void Function(AppInfo app, Offset globalPos) onTap;

  const _DockIconTile({
    required this.app,
    required this.theme,
    required this.isJiggleMode,
    required this.onTap,
  });

  @override
  State<_DockIconTile> createState() => _DockIconTileState();
}

class _DockIconTileState extends State<_DockIconTile> {
  final GlobalKey _key = GlobalKey();
  bool _pressed = false;

  void _triggerTap() {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    final pos = box?.localToGlobal(Offset.zero) ?? Offset.zero;
    widget.onTap(widget.app, pos);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: _key,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        _triggerTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.88 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.theme.iconCornerRadius),
          child: SizedBox(
            width: widget.theme.iconSize,
            height: widget.theme.iconSize,
            child: widget.app.icon != null
                ? Image.memory(widget.app.icon!, fit: BoxFit.cover)
                : Container(
                    color: Colors.blueAccent,
                    child: const Icon(Icons.apps, color: Colors.white),
                  ),
          ),
        ),
      ),
    );
  }
}
