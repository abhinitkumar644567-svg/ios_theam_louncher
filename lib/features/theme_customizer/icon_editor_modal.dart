import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:installed_apps/app_info.dart';
import '../../core/theme_engine/theme_controller.dart';
import '../../shared/widgets/frosted_glass_box.dart';

class IconEditorModal extends StatefulWidget {
  final AppInfo app;
  final ThemeController controller;

  const IconEditorModal({
    super.key,
    required this.app,
    required this.controller,
  });

  @override
  State<IconEditorModal> createState() => _IconEditorModalState();
}

class _IconEditorModalState extends State<IconEditorModal> {
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    final current =
        widget.controller.customAppLabels[widget.app.packageName] ??
            widget.app.name;
    _nameCtrl = TextEditingController(text: current);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: FrostedGlassBox(
        borderRadius: 28,
        blurRadius: 30,
        tintColor: const Color(0xFF1C1C1E).withOpacity(0.85),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 64,
                height: 64,
                child: widget.app.icon != null
                    ? Image.memory(widget.app.icon!, fit: BoxFit.cover)
                    : const Icon(Icons.apps, color: Colors.white, size: 32),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Customize App Label',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                hintText: 'App Name',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel',
                      style: TextStyle(color: Colors.white70)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007AFF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    await widget.controller.updateCustomAppLabel(
                      widget.app.packageName,
                      _nameCtrl.text,
                    );
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
