import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme_model.dart';

class ThemeController extends ChangeNotifier {
  static const String _storageKey = 'saved_ios_theme_json';
  static const String _customIconsKey = 'custom_app_labels_map';

  IosThemeModel _currentTheme = IosThemeModel.fromJson({});
  Map<String, String> _customAppLabels = {};
  bool _isLoaded = false;

  IosThemeModel get theme => _currentTheme;
  Map<String, String> get customAppLabels => _customAppLabels;
  bool get isLoaded => _isLoaded;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedJson = prefs.getString(_storageKey);

    if (savedJson != null && savedJson.isNotEmpty) {
      try {
        _currentTheme = IosThemeModel.fromJson(jsonDecode(savedJson));
      } catch (_) {
        await _loadDefaultFromAsset();
      }
    } else {
      await _loadDefaultFromAsset();
    }

    final labelsJson = prefs.getString(_customIconsKey);
    if (labelsJson != null) {
      try {
        final decoded = jsonDecode(labelsJson) as Map<String, dynamic>;
        _customAppLabels = decoded.map((k, v) => MapEntry(k, v.toString()));
      } catch (_) {}
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _loadDefaultFromAsset() async {
    try {
      final raw = await rootBundle.loadString('assets/config/default_theme.json');
      _currentTheme = IosThemeModel.fromJson(jsonDecode(raw));
    } catch (_) {
      _currentTheme = IosThemeModel.fromJson({});
    }
  }

  Future<void> updateTheme(IosThemeModel updated) async {
    _currentTheme = updated;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, updated.toRawJson());
  }

  Future<void> updateCustomAppLabel(String packageName, String newLabel) async {
    if (newLabel.trim().isEmpty) {
      _customAppLabels.remove(packageName);
    } else {
      _customAppLabels[packageName] = newLabel.trim();
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_customIconsKey, jsonEncode(_customAppLabels));
  }

  Future<void> resetToDefault() async {
    await _loadDefaultFromAsset();
    _customAppLabels.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    await prefs.remove(_customIconsKey);
  }

  // थीम को एक शेयर करने योग्य .json फाइल में एक्सपोर्ट करने के लिए
  Future<String> exportThemeToFile() async {
    final dir = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/ios_custom_theme_backup.json');
    await file.writeAsString(_currentTheme.toRawJson());
    return file.path;
  }

  // बाहर से इम्पोर्ट की गई .json फाइल से थीम अप्लाई करने के लिए
  Future<bool> importThemeFromFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return false;
      final content = await file.readAsString();
      final parsed = IosThemeModel.fromJson(jsonDecode(content));
      await updateTheme(parsed);
      return true;
    } catch (_) {
      return false;
    }
  }
}
