import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:installed_apps/app_info.dart';
import '../../core/theme_engine/theme_model.dart';
import '../../shared/widgets/frosted_glass_box.dart';

class IosFolderOverlay extends StatelessWidget {
  final String folderTitle;
  final List<AppInfo> apps;
  final IosThemeModel theme;
  final Map<String, String> customLabels;
  final VoidCallback onClose;
  final void Function(AppInfo app, Offset globalPos) onAppTap;

  const IosFolderOverlay({
    super.key,
    required this.folderTitle,
    required this.apps,
    required this.theme,
    required this.customLabels,
    required this.onClose,
    required this.onAppTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onClose,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          color: Colors.black.withOpacity(0.35),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    folderTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  FrostedGlassBox(
                    width: double.infinity,
                    height: 330,
                    borderRadius: 36,
                    blurRadius: 30,
                    tintColor: Colors.white.withOpacity(0.18),
                    padding: const EdgeInsets.all(22),
                    child: GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: apps.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.82,
                      ),
                      itemBuilder: (context, index) {
                        final app = apps[index];
                        final label = customLabels[app.packageName] ?? app.name;
                        return GestureDetector(
                          onTapDown: (details) {
                            onClose();
                            onAppTap(app, details.globalPosition);
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    theme.iconCornerRadius),
                                child: SizedBox(
                                  width: 58,
                                  height: 58,
                                  child: app.icon != null
                                      ? Image.memory(app.icon!,
                                          fit: BoxFit.cover)
                                      : const Icon(Icons.apps,
                                          color: Colors.white),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
