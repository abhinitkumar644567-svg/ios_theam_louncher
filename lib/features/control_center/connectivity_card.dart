import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/native_bridge/device_channel.dart';
import '../../shared/widgets/frosted_glass_box.dart';

class ConnectivityCard extends StatefulWidget {
  const ConnectivityCard({super.key});

  @override
  State<ConnectivityCard> createState() => _ConnectivityCardState();
}

class _ConnectivityCardState extends State<ConnectivityCard> {
  bool _airplaneMode = false;
  bool _cellularData = true;
  bool _wifiEnabled = true;
  bool _bluetoothEnabled = true;

  Widget _buildToggleCircle({
    required IconData icon,
    required bool isActive,
    required Color activeColor,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? activeColor : Colors.white.withOpacity(0.14),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FrostedGlassBox(
      width: 152,
      height: 152,
      borderRadius: 26,
      padding: const EdgeInsets.all(14),
      tintColor: Colors.black.withOpacity(0.32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildToggleCircle(
                icon: CupertinoIcons.airplane,
                isActive: _airplaneMode,
                activeColor: const Color(0xFFFF9500),
                onTap: () {
                  setState(() {
                    _airplaneMode = !_airplaneMode;
                    if (_airplaneMode) {
                      _wifiEnabled = false;
                      _cellularData = false;
                    }
                  });
                },
              ),
              _buildToggleCircle(
                icon: CupertinoIcons.antenna_radiowaves_left_right,
                isActive: _cellularData,
                activeColor: const Color(0xFF34C759),
                onTap: () => setState(() => _cellularData = !_cellularData),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildToggleCircle(
                icon: CupertinoIcons.wifi,
                isActive: _wifiEnabled,
                activeColor: const Color(0xFF007AFF),
                onTap: () {
                  setState(() => _wifiEnabled = !_wifiEnabled);
                  DeviceControlChannel.openWifiPanel();
                },
                onLongPress: DeviceControlChannel.openWifiPanel,
              ),
              _buildToggleCircle(
                icon: CupertinoIcons.bluetooth,
                isActive: _bluetoothEnabled,
                activeColor: const Color(0xFF007AFF),
                onTap: () {
                  setState(() => _bluetoothEnabled = !_bluetoothEnabled);
                  DeviceControlChannel.openBluetoothSettings();
                },
                onLongPress: DeviceControlChannel.openBluetoothSettings,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
