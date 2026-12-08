import 'dart:convert';
import 'package:flutter/material.dart';

class IosThemeModel {
  final String themeName;
  final double iconSize;
  final double iconCornerRadius;
  final int gridColumns;
  final int gridRows;
  final bool showIconLabels;
  final double dockBlurRadius;
  final double dockOpacity;
  final double controlCenterBlur;
  final double springStiffness;
  final double springDamping;
  final int wallpaperGradientStart;
  final int wallpaperGradientMid;
  final int wallpaperGradientEnd;
  final String customWallpaperPath;
  final bool useDarkGlass;
  final bool showDynamicIsland;

  const IosThemeModel({
    required this.themeName,
    required this.iconSize,
    required this.iconCornerRadius,
    required this.gridColumns,
    required this.gridRows,
    required this.showIconLabels,
    required this.dockBlurRadius,
    required this.dockOpacity,
    required this.controlCenterBlur,
    required this.springStiffness,
    required this.springDamping,
    required this.wallpaperGradientStart,
    required this.wallpaperGradientMid,
    required this.wallpaperGradientEnd,
    required this.customWallpaperPath,
    required this.useDarkGlass,
    required this.showDynamicIsland,
  });

  factory IosThemeModel.fromJson(Map<String, dynamic> json) {
    return IosThemeModel(
      themeName: json['themeName'] as String? ?? 'iOS Custom',
      iconSize: (json['iconSize'] as num?)?.toDouble() ?? 60.0,
      iconCornerRadius: (json['iconCornerRadius'] as num?)?.toDouble() ?? 14.5,
      gridColumns: (json['gridColumns'] as num?)?.toInt() ?? 4,
      gridRows: (json['gridRows'] as num?)?.toInt() ?? 6,
      showIconLabels: json['showIconLabels'] as bool? ?? true,
      dockBlurRadius: (json['dockBlurRadius'] as num?)?.toDouble() ?? 28.0,
      dockOpacity: (json['dockOpacity'] as num?)?.toDouble() ?? 0.24,
      controlCenterBlur: (json['controlCenterBlur'] as num?)?.toDouble() ?? 35.0,
      springStiffness: (json['springStiffness'] as num?)?.toDouble() ?? 380.0,
      springDamping: (json['springDamping'] as num?)?.toDouble() ?? 26.0,
      wallpaperGradientStart: _parseHexColor(json['wallpaperGradientStart'], 0xFF1A2A6C),
      wallpaperGradientMid: _parseHexColor(json['wallpaperGradientMid'], 0xFFB21F1F),
      wallpaperGradientEnd: _parseHexColor(json['wallpaperGradientEnd'], 0xFFFDBB2D),
      customWallpaperPath: json['customWallpaperPath'] as String? ?? '',
      useDarkGlass: json['useDarkGlass'] as bool? ?? true,
      showDynamicIsland: json['showDynamicIsland'] as bool? ?? true,
    );
  }

  static int _parseHexColor(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is String && value.isNotEmpty) {
      return int.tryParse(value) ?? fallback;
    }
    return fallback;
  }

  Map<String, dynamic> toJson() {
    return {
      'themeName': themeName,
      'iconSize': iconSize,
      'iconCornerRadius': iconCornerRadius,
      'gridColumns': gridColumns,
      'gridRows': gridRows,
      'showIconLabels': showIconLabels,
      'dockBlurRadius': dockBlurRadius,
      'dockOpacity': dockOpacity,
      'controlCenterBlur': controlCenterBlur,
      'springStiffness': springStiffness,
      'springDamping': springDamping,
      'wallpaperGradientStart': '0x${wallpaperGradientStart.toRadixString(16).toUpperCase()}',
      'wallpaperGradientMid': '0x${wallpaperGradientMid.toRadixString(16).toUpperCase()}',
      'wallpaperGradientEnd': '0x${wallpaperGradientEnd.toRadixString(16).toUpperCase()}',
      'customWallpaperPath': customWallpaperPath,
      'useDarkGlass': useDarkGlass,
      'showDynamicIsland': showDynamicIsland,
    };
  }

  String toRawJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  IosThemeModel copyWith({
    String? themeName,
    double? iconSize,
    double? iconCornerRadius,
    int? gridColumns,
    int? gridRows,
    bool? showIconLabels,
    double? dockBlurRadius,
    double? dockOpacity,
    double? controlCenterBlur,
    double? springStiffness,
    double? springDamping,
    int? wallpaperGradientStart,
    int? wallpaperGradientMid,
    int? wallpaperGradientEnd,
    String? customWallpaperPath,
    bool? useDarkGlass,
    bool? showDynamicIsland,
  }) {
    return IosThemeModel(
      themeName: themeName ?? this.themeName,
      iconSize: iconSize ?? this.iconSize,
      iconCornerRadius: iconCornerRadius ?? this.iconCornerRadius,
      gridColumns: gridColumns ?? this.gridColumns,
      gridRows: gridRows ?? this.gridRows,
      showIconLabels: showIconLabels ?? this.showIconLabels,
      dockBlurRadius: dockBlurRadius ?? this.dockBlurRadius,
      dockOpacity: dockOpacity ?? this.dockOpacity,
      controlCenterBlur: controlCenterBlur ?? this.controlCenterBlur,
      springStiffness: springStiffness ?? this.springStiffness,
      springDamping: springDamping ?? this.springDamping,
      wallpaperGradientStart: wallpaperGradientStart ?? this.wallpaperGradientStart,
      wallpaperGradientMid: wallpaperGradientMid ?? this.wallpaperGradientMid,
      wallpaperGradientEnd: wallpaperGradientEnd ?? this.wallpaperGradientEnd,
      customWallpaperPath: customWallpaperPath ?? this.customWallpaperPath,
      useDarkGlass: useDarkGlass ?? this.useDarkGlass,
      showDynamicIsland: showDynamicIsland ?? this.showDynamicIsland,
    );
  }

  Color get glassTintColor => useDarkGlass
      ? Colors.black.withOpacity(dockOpacity)
      : Colors.white.withOpacity(dockOpacity);

  Color get glassBorderColor => useDarkGlass
      ? Colors.white.withOpacity(0.18)
      : Colors.white.withOpacity(0.45);
}
