import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../shared/widgets/frosted_glass_box.dart';

class IosLockScreenView extends StatefulWidget {
  final VoidCallback onUnlock;

  const IosLockScreenView({super.key, required this.onUnlock});

  @override
  State<IosLockScreenView> createState() => _IosLockScreenViewState();
}

class _IosLockScreenViewState extends State<IosLockScreenView> {
  late Timer _timer;
  DateTime _now = DateTime.now();
  double _dragOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('HH:mm').format(_now);
    final dateStr = DateFormat('EEEE, d MMMM').format(_now);

    return GestureDetector(
      onVerticalDragUpdate: (details) {
        setState(() {
          _dragOffset = (_dragOffset + details.delta.dy).clamp(-400.0, 0.0);
        });
      },
      onVerticalDragEnd: (details) {
        if (_dragOffset < -120 || (details.primaryVelocity ?? 0) < -400) {
          HapticFeedback.mediumImpact();
          widget.onUnlock();
        } else {
          setState(() => _dragOffset = 0.0);
        }
      },
      child: Transform.translate(
        offset: Offset(0, _dragOffset),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 54),
          child: Column(
            children: [
              const Icon(CupertinoIcons.lock_fill, color: Colors.white, size: 22),
              const SizedBox(height: 12),
              Text(
                dateStr,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.88),
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                timeStr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 84,
                  fontWeight: FontWeight.w700,
                  height: 1.02,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(height: 20),
              // iOS 27 Lock Screen Widgets Row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FrostedGlassBox(
                    borderRadius: 18,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    tintColor: Colors.white.withOpacity(0.14),
                    child: const Row(
                      children: [
                        Icon(CupertinoIcons.cloud_sun_fill,
                            color: Colors.amber, size: 20),
                        SizedBox(width: 8),
                        Text(
                          '24° Clear',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FrostedGlassBox(
                    borderRadius: 18,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    tintColor: Colors.white.withOpacity(0.14),
                    child: const Row(
                      children: [
                        Icon(CupertinoIcons.calendar,
                            color: Color(0xFFFF3B30), size: 18),
                        SizedBox(width: 8),
                        Text(
                          'No Events',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                children: [
                  Text(
                    'Swipe up to open',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 134,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
