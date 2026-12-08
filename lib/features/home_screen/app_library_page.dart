import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:installed_apps/app_info.dart';
import '../../core/theme_engine/spring_physics.dart';
import '../../core/theme_engine/theme_model.dart';
import '../../shared/widgets/frosted_glass_box.dart';

class AppLibraryPage extends StatefulWidget {
  final List<AppInfo> allApps;
  final IosThemeModel theme;
  final Map<String, String> customLabels;
  final void Function(AppInfo app, Offset globalPos) onAppTap;
  final void Function(String title, List<AppInfo> apps) onOpenFolder;

  const AppLibraryPage({
    super.key,
    required this.allApps,
    required this.theme,
    required this.customLabels,
    required this.onAppTap,
    required this.onOpenFolder,
  });

  @override
  State<AppLibraryPage> createState() => _AppLibraryPageState();
}

class _AppLibraryPageState extends State<AppLibraryPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Map<String, List<AppInfo>> _categorizeApps() {
    final Map<String, List<AppInfo>> groups = {
      'Recently Added': [],
      'Social & Chat': [],
      'Tools & Utilities': [],
      'Entertainment': [],
      'Productivity': [],
      'Other Apps': [],
    };

    for (final app in widget.allApps) {
      final pkg = app.packageName.toLowerCase();
      if (pkg.contains('whatsapp') ||
          pkg.contains('telegram') ||
          pkg.contains('instagram') ||
          pkg.contains('facebook') ||
          pkg.contains('snapchat') ||
          pkg.contains('message')) {
        groups['Social & Chat']!.add(app);
      } else if (pkg.contains('youtube') ||
          pkg.contains('music') ||
          pkg.contains('video') ||
          pkg.contains('game') ||
          pkg.contains('spotify') ||
          pkg.contains('netflix')) {
        groups['Entertainment']!.add(app);
      } else if (pkg.contains('chrome') ||
          pkg.contains('docs') ||
          pkg.contains('drive') ||
          pkg.contains('sheets') ||
          pkg.contains('notes') ||
          pkg.contains('mail')) {
        groups['Productivity']!.add(app);
      } else if (pkg.contains('settings') ||
          pkg.contains('camera') ||
          pkg.contains('calc') ||
          pkg.contains('clock') ||
          pkg.contains('file') ||
          pkg.contains('termux')) {
        groups['Tools & Utilities']!.add(app);
      } else {
        groups['Other Apps']!.add(app);
      }
    }

    groups['Recently Added'] = widget.allApps.take(8).toList();
    groups.removeWhere((_, list) => list.isEmpty);
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _query.isEmpty
        ? <AppInfo>[]
        : widget.allApps.where((app) {
            final name =
                (widget.customLabels[app.packageName] ?? app.name).toLowerCase();
            return name.contains(_query.toLowerCase());
          }).toList();

    final categories = _categorizeApps();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
        child: Column(
          children: [
            // iOS App Library Search Bar
            FrostedGlassBox(
              height: 44,
              borderRadius: 16,
              blurRadius: 25,
              tintColor: Colors.black.withOpacity(0.28),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Icon(CupertinoIcons.search,
                      color: Colors.white.withOpacity(0.75), size: 19),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (val) => setState(() => _query = val),
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'App Library',
                        hintStyle: TextStyle(
                          color: Colors.white.withOpacity(0.65),
                          fontSize: 15,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                      child: Icon(CupertinoIcons.clear_circled_solid,
                          color: Colors.white.withOpacity(0.7), size: 18),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            Expanded(
              child: _query.isNotEmpty
                  ? ListView.builder(
                      physics: IosSpringPhysics.pageScrollPhysics,
                      itemCount: filtered.length,
                      itemBuilder: (context, idx) {
                        final app = filtered[idx];
                        final label =
                            widget.customLabels[app.packageName] ?? app.name;
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: app.icon != null
                                  ? Image.memory(app.icon!, fit: BoxFit.cover)
                                  : const Icon(Icons.apps, color: Colors.white),
                            ),
                          ),
                          title: Text(
                            label,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w500),
                          ),
                          onTap: () => widget.onAppTap(app, const Offset(160, 300)),
                        );
                      },
                    )
                  : GridView.builder(
                      physics: IosSpringPhysics.pageScrollPhysics,
                      padding: const EdgeInsets.only(bottom: 30),
                      itemCount: categories.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 18,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.84,
                      ),
                      itemBuilder: (context, index) {
                        final title = categories.keys.elementAt(index);
                        final apps = categories[title]!;
                        return _CategoryPodCard(
                          title: title,
                          apps: apps,
                          theme: widget.theme,
                          onAppTap: widget.onAppTap,
                          onExpandFolder: () =>
                              widget.onOpenFolder(title, apps),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryPodCard extends StatelessWidget {
  final String title;
  final List<AppInfo> apps;
  final IosThemeModel theme;
  final void Function(AppInfo app, Offset globalPos) onAppTap;
  final VoidCallback onExpandFolder;

  const _CategoryPodCard({
    required this.title,
    required this.apps,
    required this.theme,
    required this.onAppTap,
    required this.onExpandFolder,
  });

  @override
  Widget build(BuildContext context) {
    final topThree = apps.take(3).toList();
    final miniFour = apps.skip(3).take(4).toList();

    return Column(
      children: [
        Expanded(
          child: FrostedGlassBox(
            borderRadius: 28,
            blurRadius: 25,
            tintColor: Colors.black.withOpacity(0.25),
            padding: const EdgeInsets.all(14),
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                ...topThree.map((app) => GestureDetector(
                      onTapDown: (d) => onAppTap(app, d.globalPosition),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: app.icon != null
                            ? Image.memory(app.icon!, fit: BoxFit.cover)
                            : const Icon(Icons.apps, color: Colors.white),
                      ),
                    )),
                if (miniFour.isNotEmpty)
                  GestureDetector(
                    onTap: onExpandFolder,
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                      physics: const NeverScrollableScrollPhysics(),
                      children: miniFour
                          .map((app) => ClipRRect(
                                borderRadius: BorderRadius.circular(7),
                                child: app.icon != null
                                    ? Image.memory(app.icon!, fit: BoxFit.cover)
                                    : const SizedBox.shrink(),
                              ))
                          .toList(),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
