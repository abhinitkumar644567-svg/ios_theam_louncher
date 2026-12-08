import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme_engine/theme_controller.dart';
import '../../shared/widgets/frosted_glass_box.dart';

class ThemeCustomizerPanel extends StatelessWidget {
  final ThemeController controller;
  final VoidCallback onClose;
  final VoidCallback onPreviewLockScreen;

  const ThemeCustomizerPanel({
    super.key,
    required this.controller,
    required this.onClose,
    required this.onPreviewLockScreen,
  });

  Widget _buildSliderTile({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white, fontSize: 13.5)),
            Text(value.toStringAsFixed(1),
                style: TextStyle(
                    color: Colors.white.withOpacity(0.7), fontSize: 12.5)),
          ],
        ),
        CupertinoSlider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          activeColor: const Color(0xFF007AFF),
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = controller.theme;

    return Container(
      color: Colors.black.withOpacity(0.55),
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 20),
      child: FrostedGlassBox(
        borderRadius: 32,
        blurRadius: 35,
        tintColor: const Color(0xFF161618).withOpacity(0.84),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'iOS 27 Theme Studio',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(CupertinoIcons.xmark,
                        color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildSliderTile(
                    label: 'Icon Size',
                    value: t.iconSize,
                    min: 44,
                    max: 74,
                    onChanged: (v) =>
                        controller.updateTheme(t.copyWith(iconSize: v)),
                  ),
                  _buildSliderTile(
                    label: 'Icon Corner Radius (Squircle)',
                    value: t.iconCornerRadius,
                    min: 6,
                    max: 32,
                    onChanged: (v) => controller
                        .updateTheme(t.copyWith(iconCornerRadius: v)),
                  ),
                  _buildSliderTile(
                    label: 'Dock & Glass Blur Intensity',
                    value: t.dockBlurRadius,
                    min: 5,
                    max: 45,
                    onChanged: (v) =>
                        controller.updateTheme(t.copyWith(dockBlurRadius: v)),
                  ),
                  _buildSliderTile(
                    label: 'Control Center Blur',
                    value: t.controlCenterBlur,
                    min: 10,
                    max: 50,
                    onChanged: (v) => controller
                        .updateTheme(t.copyWith(controlCenterBlur: v)),
                  ),
                  _buildSliderTile(
                    label: 'Spring Stiffness (Animation Speed)',
                    value: t.springStiffness,
                    min: 180,
                    max: 650,
                    onChanged: (v) => controller
                        .updateTheme(t.copyWith(springStiffness: v)),
                  ),
                  const Divider(color: Colors.white24, height: 24),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show App Labels',
                        style: TextStyle(color: Colors.white, fontSize: 14)),
                    value: t.showIconLabels,
                    activeColor: const Color(0xFF34C759),
                    onChanged: (v) =>
                        controller.updateTheme(t.copyWith(showIconLabels: v)),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Dark Frosted Glass',
                        style: TextStyle(color: Colors.white, fontSize: 14)),
                    value: t.useDarkGlass,
                    activeColor: const Color(0xFF34C759),
                    onChanged: (v) =>
                        controller.updateTheme(t.copyWith(useDarkGlass: v)),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Dynamic Island Pill',
                        style: TextStyle(color: Colors.white, fontSize: 14)),
                    value: t.showDynamicIsland,
                    activeColor: const Color(0xFF34C759),
                    onChanged: (v) => controller
                        .updateTheme(t.copyWith(showDynamicIsland: v)),
                  ),
                  const SizedBox(height: 10),

                  // कस्टम गैलरी वॉलपेपर चुनने का बटन
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.14),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(CupertinoIcons.photo),
                    label: const Text('Pick Wallpaper from Gallery'),
                    onPressed: () async {
                      final res = await FilePicker.platform
                          .pickFiles(type: FileType.image);
                      if (res != null && res.files.single.path != null) {
                        controller.updateTheme(t.copyWith(
                            customWallpaperPath: res.files.single.path!));
                      }
                    },
                  ),
                  const SizedBox(height: 10),

                  // लॉक स्क्रीन प्रीव्यू बटन
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5856D6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(CupertinoIcons.lock_shield),
                    label: const Text('Preview iOS Lock Screen'),
                    onPressed: () {
                      onClose();
                      onPreviewLockScreen();
                    },
                  ),
                  const SizedBox(height: 10),

                  // थीम एक्सपोर्ट और इम्पोर्ट बटन
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white38),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const Icon(CupertinoIcons.share, size: 18),
                          label: const Text('Export JSON'),
                          onPressed: () async {
                            HapticFeedback.mediumImpact();
                            final path = await controller.exportThemeToFile();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Saved: $path')),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white38),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const Icon(CupertinoIcons.folder_open, size: 18),
                          label: const Text('Import JSON'),
                          onPressed: () async {
                            final res = await FilePicker.platform.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: ['json'],
                            );
                            if (res != null && res.files.single.path != null) {
                              await controller
                                  .importThemeFromFile(res.files.single.path!);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: controller.resetToDefault,
                    child: const Text('Reset to Default iOS 27 Theme',
                        style: TextStyle(color: Color(0xFFFF453A))),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
