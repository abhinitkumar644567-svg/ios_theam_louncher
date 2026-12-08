import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/native_bridge/device_channel.dart';
import '../../shared/widgets/frosted_glass_box.dart';
import 'connectivity_card.dart';
import 'media_player_card.dart';
import 'vertical_slider.dart';

class ControlCenterSheet extends StatefulWidget {
  final double blurIntensity;
  final VoidCallback onClose;
  final VoidCallback onOpenCustomizer;

  const ControlCenterSheet({
    super.key,
    required this.blurIntensity,
    required this.onClose,
    required this.onOpenCustomizer,
  });

  @override
  State<ControlCenterSheet> createState() => _ControlCenterSheetState();
}

class _ControlCenterSheetState extends State<ControlCenterSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  double _brightness = 0.6;
  double _volume = 0.5;
  bool _flashlightOn = false;
  bool _rotationLocked = false;
  bool _dndEnabled = false;
  int _batteryLevel = 88;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, -0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    ));

    _animController.forward();
    _syncSystemValues();
  }

  Future<void> _syncSystemValues() async {
    final b = await DeviceControlChannel.getBrightness();
    final v = await DeviceControlChannel.getVolume();
    final bat = await DeviceControlChannel.getBatteryLevel();
    if (mounted) {
      setState(() {
        _brightness = b;
        _volume = v;
        _batteryLevel = bat;
      });
    }
  }

  Future<void> _dismiss() async {
    await _animController.reverse();
    widget.onClose();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Widget _buildQuickSquare({
    required IconData icon,
    required bool active,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: FrostedGlassBox(
        width: 68,
        height: 68,
        borderRadius: 22,
        tintColor: active
            ? Colors.white.withOpacity(0.92)
            : Colors.black.withOpacity(0.32),
        child: Center(
          child: Icon(
            icon,
            size: 28,
            color: active ? activeColor : Colors.white,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: GestureDetector(
        onTap: _dismiss,
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) < -250) {
            _dismiss();
          }
        },
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: widget.blurIntensity,
            sigmaY: widget.blurIntensity,
          ),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black.withOpacity(0.35),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
            child: SlideTransition(
              position: _slideAnim,
              child: GestureDetector(
                onTap: () {}, // पैनल के अंदर टैप करने पर बंद न हो
                child: Column(
                  children: [
                    // टॉप स्टेटस बार (iOS 27 स्टाइल)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(CupertinoIcons.wifi,
                                color: Colors.white, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              '$_batteryLevel%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(CupertinoIcons.battery_75_percent,
                                color: Colors.white, size: 20),
                          ],
                        ),
                        // थीम स्टूडियो शॉर्टकट बटन
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            widget.onClose();
                            widget.onOpenCustomizer();
                          },
                          child: FrostedGlassBox(
                            borderRadius: 16,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            tintColor: Colors.white.withOpacity(0.18),
                            child: const Row(
                              children: [
                                Icon(CupertinoIcons.slider_horizontal_3,
                                    color: Colors.white, size: 15),
                                SizedBox(width: 6),
                                Text(
                                  'Theme Studio',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // रो 1: Connectivity + Media Player
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ConnectivityCard(),
                        MediaPlayerCard(),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // रो 2: Orientation Lock + Focus + Brightness & Volume Sliders
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 152,
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildQuickSquare(
                                    icon: _rotationLocked
                                        ? CupertinoIcons.lock_rotation
                                        : CupertinoIcons.lock_rotation_open,
                                    active: _rotationLocked,
                                    activeColor: const Color(0xFFFF3B30),
                                    onTap: () => setState(() =>
                                        _rotationLocked = !_rotationLocked),
                                  ),
                                  _buildQuickSquare(
                                    icon: CupertinoIcons.moon_fill,
                                    active: _dndEnabled,
                                    activeColor: const Color(0xFF5856D6),
                                    onTap: () => setState(
                                        () => _dndEnabled = !_dndEnabled),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Focus Pill Bar
                              FrostedGlassBox(
                                width: 152,
                                height: 68,
                                borderRadius: 22,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                tintColor: _dndEnabled
                                    ? Colors.white.withOpacity(0.92)
                                    : Colors.black.withOpacity(0.32),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _dndEnabled
                                            ? const Color(0xFF5856D6)
                                            : Colors.white.withOpacity(0.15),
                                      ),
                                      child: const Icon(
                                        CupertinoIcons.moon_stars_fill,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      _dndEnabled ? 'Do Not\nDisturb' : 'Focus',
                                      style: TextStyle(
                                        color: _dndEnabled
                                            ? Colors.black
                                            : Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // दाईं ओर Brightness और Volume Sliders
                        SizedBox(
                          width: 152,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IosVerticalSlider(
                                value: _brightness,
                                icon: CupertinoIcons.sun_max_fill,
                                onChanged: (val) async {
                                  setState(() => _brightness = val);
                                  final ok =
                                      await DeviceControlChannel.setBrightness(
                                          val);
                                  if (!ok) {
                                    await DeviceControlChannel
                                        .requestWriteSettings();
                                  }
                                },
                              ),
                              IosVerticalSlider(
                                value: _volume,
                                icon: _volume == 0
                                    ? CupertinoIcons.speaker_slash_fill
                                    : CupertinoIcons.speaker_2_fill,
                                onChanged: (val) {
                                  setState(() => _volume = val);
                                  DeviceControlChannel.setVolume(val);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // रो 3: Flashlight, Timer, Calculator, Camera
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildQuickSquare(
                          icon: _flashlightOn
                              ? CupertinoIcons.flashlight_on_fill
                              : CupertinoIcons.flashlight_off_fill,
                          active: _flashlightOn,
                          activeColor: const Color(0xFF007AFF),
                          onTap: () async {
                            final next = !_flashlightOn;
                            final ok =
                                await DeviceControlChannel.toggleFlashlight(
                                    next);
                            if (ok) {
                              setState(() => _flashlightOn = next);
                            }
                          },
                        ),
                        _buildQuickSquare(
                          icon: CupertinoIcons.timer,
                          active: false,
                          activeColor: Colors.orange,
                          onTap: _dismiss,
                        ),
                        _buildQuickSquare(
                          icon: CupertinoIcons.plus_slash_minus,
                          active: false,
                          activeColor: Colors.orange,
                          onTap: _dismiss,
                        ),
                        _buildQuickSquare(
                          icon: CupertinoIcons.camera_fill,
                          active: false,
                          activeColor: Colors.white,
                          onTap: _dismiss,
                        ),
                      ],
                    ),
                    const Spacer(),
                    // नीचे से ऊपर स्वाइप इंडिकेटर बार
                    Container(
                      width: 130,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(10),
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
