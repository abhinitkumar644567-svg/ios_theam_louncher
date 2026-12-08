import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:installed_apps/app_info.dart';
import 'package:installed_apps/installed_apps.dart';
import '../../core/native_bridge/device_channel.dart';
import '../../core/theme_engine/spring_physics.dart';
import '../../core/theme_engine/theme_controller.dart';
import '../app_transitions/app_launch_animator.dart';
import '../control_center/control_center_sheet.dart';
import '../lock_screen/dynamic_island.dart';
import '../lock_screen/lock_screen_view.dart';
import '../theme_customizer/customizer_panel.dart';
import '../theme_customizer/icon_editor_modal.dart';
import 'app_library_page.dart';
import 'dock_bar.dart';
import 'folder_overlay.dart';

class IosHomeScreen extends StatefulWidget {
  final ThemeController themeController;

  const IosHomeScreen({super.key, required this.themeController});

  @override
  State<IosHomeScreen> createState() => _IosHomeScreenState();
}

class _IosHomeScreenState extends State<IosHomeScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _jiggleController;

  List<AppInfo> _installedApps = [];
  bool _loadingApps = true;
  int _currentPage = 0;
  int _batteryLevel = 88;

  bool _isJiggleMode = false;
  bool _showControlCenter = false;
  bool _showCustomizer = false;
  bool _showLockScreen = false;

  String? _openFolderTitle;
  List<AppInfo> _openFolderApps = [];

  @override
  void initState() {
    super.initState();
    _jiggleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );
    _loadAppsAndSystem();
  }

  Future<void> _loadAppsAndSystem() async {
    final apps = await InstalledApps.getInstalledApps(true, true);
    apps.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final bat = await DeviceControlChannel.getBatteryLevel();
    await DeviceControlChannel.startOverlayService();

    if (mounted) {
      setState(() {
        _installedApps = apps;
        _batteryLevel = bat;
        _loadingApps = false;
      });
    }
  }

  void _toggleJiggleMode(bool enable) {
    setState(() => _isJiggleMode = enable);
    if (enable) {
      HapticFeedback.mediumImpact();
      _jiggleController.repeat(reverse: true);
    } else {
      _jiggleController.stop();
      _jiggleController.value = 0.0;
    }
  }

  void _launchApp(AppInfo app, Offset origin) {
    if (_isJiggleMode) {
      showDialog(
        context: context,
        builder: (_) =>
            IconEditorModal(app: app, controller: widget.themeController),
      );
      return;
    }

    final t = widget.themeController.theme;
    AppLaunchAnimator.launchWithIosTransition(
      context: context,
      app: app,
      iconOrigin: origin,
      iconSize: t.iconSize,
      cornerRadius: t.iconCornerRadius,
      stiffness: t.springStiffness,
      damping: t.springDamping,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _jiggleController.dispose();
    super.dispose();
  }

  Widget _buildWallpaperBackground() {
    final t = widget.themeController.theme;
    if (t.customWallpaperPath.isNotEmpty &&
        File(t.customWallpaperPath).existsSync()) {
      return Image.file(
        File(t.customWallpaperPath),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(t.wallpaperGradientStart),
            Color(t.wallpaperGradientMid),
            Color(t.wallpaperGradientEnd),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.themeController,
      builder: (context, _) {
        final t = widget.themeController.theme;
        final dockApps = _installedApps.take(4).toList();
        final gridApps = _installedApps.skip(4).toList();
        final perPage = t.gridColumns * t.gridRows;
        final pageCount =
            gridApps.isEmpty ? 1 : (gridApps.length / perPage).ceil();

        return Scaffold(
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              // 1. वॉलपेपर लेयर
              _buildWallpaperBackground(),

              // 2. मुख्य होम स्क्रीन लेआउट
              GestureDetector(
                onTap: () {
                  if (_isJiggleMode) _toggleJiggleMode(false);
                },
                onVerticalDragEnd: (details) {
                  // ऊपर से नीचे स्वाइप करने पर Control Center खुलेगा
                  if ((details.primaryVelocity ?? 0) > 350) {
                    HapticFeedback.lightImpact();
                    setState(() => _showControlCenter = true);
                  }
                },
                child: SafeArea(
                  child: Column(
                    children: [
                      // टॉप बार: Dynamic Island + Edit Done बटन
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (_isJiggleMode)
                              GestureDetector(
                                onTap: () =>
                                    setState(() => _showCustomizer = true),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.24),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Text(
                                    '+ Customize',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              )
                            else
                              const SizedBox(width: 72),

                            if (t.showDynamicIsland)
                              DynamicIslandWidget(
                                batteryLevel: _batteryLevel,
                                themeName: t.themeName,
                              )
                            else
                              const SizedBox.shrink(),

                            if (_isJiggleMode)
                              GestureDetector(
                                onTap: () => _toggleJiggleMode(false),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.88),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Text(
                                    'Done',
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              )
                            else
                              GestureDetector(
                                onTap: () =>
                                    setState(() => _showControlCenter = true),
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.25),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    CupertinoIcons.slider_horizontal_3,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // पेजेज (Home Pages + सबसे दाईं ओर App Library)
                      Expanded(
                        child: _loadingApps
                            ? const Center(
                                child: CupertinoActivityIndicator(
                                    color: Colors.white, radius: 14),
                              )
                            : PageView.builder(
                                controller: _pageController,
                                physics: IosSpringPhysics.pageScrollPhysics,
                                itemCount: pageCount + 1,
                                onPageChanged: (idx) =>
                                    setState(() => _currentPage = idx),
                                itemBuilder: (context, pageIdx) {
                                  if (pageIdx == pageCount) {
                                    return AppLibraryPage(
                                      allApps: _installedApps,
                                      theme: t,
                                      customLabels:
                                          widget.themeController.customAppLabels,
                                      onAppTap: _launchApp,
                                      onOpenFolder: (title, apps) {
                                        setState(() {
                                          _openFolderTitle = title;
                                          _openFolderApps = apps;
                                        });
                                      },
                                    );
                                  }

                                  final start = pageIdx * perPage;
                                  final end = math.min(
                                      start + perPage, gridApps.length);
                                  final pageApps = gridApps.sublist(start, end);

                                  return GestureDetector(
                                    onLongPress: () => _toggleJiggleMode(true),
                                    child: GridView.builder(
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      padding: const EdgeInsets.fromLTRB(
                                          18, 12, 18, 8),
                                      itemCount: pageApps.length,
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: t.gridColumns,
                                        mainAxisSpacing: 14,
                                        crossAxisSpacing: 14,
                                        childAspectRatio: 0.78,
                                      ),
                                      itemBuilder: (context, idx) {
                                        final app = pageApps[idx];
                                        final label = widget.themeController
                                                .customAppLabels[
                                                app.packageName] ??
                                            app.name;

                                        return _HomeAppIconTile(
                                          app: app,
                                          label: label,
                                          themeController:
                                              widget.themeController,
                                          isJiggleMode: _isJiggleMode,
                                          jiggleAnim: _jiggleController,
                                          onTap: (pos) => _launchApp(app, pos),
                                          onLongPress: () =>
                                              _toggleJiggleMode(true),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                      ),

                      // पेज इंडिकेटर डॉट्स
                      if (_currentPage < pageCount)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(pageCount + 1, (idx) {
                              final active = idx == _currentPage;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                width: active ? 8 : 6,
                                height: active ? 8 : 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: active
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.38),
                                ),
                              );
                            }),
                          ),
                        ),

                      // नीचे का Frosted Glass Dock
                      if (_currentPage < pageCount)
                        IosDockBar(
                          dockApps: dockApps,
                          theme: t,
                          isJiggleMode: _isJiggleMode,
                          onAppTap: _launchApp,
                          onLongPressDock: () => _toggleJiggleMode(true),
                        ),
                    ],
                  ),
                ),
              ),

              // 3. Folder Overlay लेयर
              if (_openFolderTitle != null)
                IosFolderOverlay(
                  folderTitle: _openFolderTitle!,
                  apps: _openFolderApps,
                  theme: t,
                  customLabels: widget.themeController.customAppLabels,
                  onClose: () => setState(() => _openFolderTitle = null),
                  onAppTap: _launchApp,
                ),

              // 4. iOS Control Center लेयर
              if (_showControlCenter)
                ControlCenterSheet(
                  blurIntensity: t.controlCenterBlur,
                  onClose: () => setState(() => _showControlCenter = false),
                  onOpenCustomizer: () =>
                      setState(() => _showCustomizer = true),
                ),

              // 5. लाइव Theme Customizer Studio लेयर
              if (_showCustomizer)
                ThemeCustomizerPanel(
                  controller: widget.themeController,
                  onClose: () => setState(() => _showCustomizer = false),
                  onPreviewLockScreen: () =>
                      setState(() => _showLockScreen = true),
                ),

              // 6. iOS Lock Screen लेयर
              if (_showLockScreen)
                IosLockScreenView(
                  onUnlock: () => setState(() => _showLockScreen = false),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeAppIconTile extends StatefulWidget {
  final AppInfo app;
  final String label;
  final ThemeController themeController;
  final bool isJiggleMode;
  final Animation<double> jiggleAnim;
  final ValueChanged<Offset> onTap;
  final VoidCallback onLongPress;

  const _HomeAppIconTile({
    required this.app,
    required this.label,
    required this.themeController,
    required this.isJiggleMode,
    required this.jiggleAnim,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  State<_HomeAppIconTile> createState() => _HomeAppIconTileState();
}

class _HomeAppIconTileState extends State<_HomeAppIconTile> {
  final GlobalKey _iconKey = GlobalKey();
  bool _pressed = false;

  void _handleTap() {
    final box = _iconKey.currentContext?.findRenderObject() as RenderBox?;
    final pos = box?.localToGlobal(Offset.zero) ?? Offset.zero;
    widget.onTap(pos);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.themeController.theme;

    return GestureDetector(
      key: _iconKey,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        _handleTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: widget.jiggleAnim,
        builder: (context, child) {
          final angle = widget.isJiggleMode
              ? (widget.jiggleAnim.value - 0.5) * 0.08
              : 0.0;
          return Transform.rotate(angle: angle, child: child);
        },
        child: AnimatedScale(
          scale: _pressed ? 0.88 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(t.iconCornerRadius),
                child: SizedBox(
                  width: t.iconSize,
                  height: t.iconSize,
                  child: widget.app.icon != null
                      ? Image.memory(widget.app.icon!, fit: BoxFit.cover)
                      : Container(
                          color: Colors.blueGrey,
                          child: const Icon(Icons.apps, color: Colors.white),
                        ),
                ),
              ),
              if (t.showIconLabels) ...[
                const SizedBox(height: 5),
                Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
