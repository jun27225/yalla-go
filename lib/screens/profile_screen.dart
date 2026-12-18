import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../providers/navigation_provider.dart';
import '../providers/places_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_image.dart';
import '../widgets/brand_logo.dart';
import '../widgets/place_cards.dart';

/// Screen 12 – local profile: name, optional photo, favorites shortcut,
/// visited places, theme and app info. Nothing leaves the device.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final places = context.watch<PlacesProvider>();
    final visited = places.placesByIds(user.visitedIds);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text('Profile', style: text.headlineMedium),
          const SizedBox(height: 20),
          // ---- Identity ----
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Stack(
                    children: [
                      FileAvatar(path: user.avatarPath, fallbackText: user.displayName, radius: 38),
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: IconButton.filled(
                          tooltip: 'Change photo',
                          iconSize: 16,
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _changePhoto(context),
                          icon: const Icon(Icons.photo_camera_rounded),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.displayName, style: text.titleLarge),
                        const SizedBox(height: 2),
                        Text('Saved on this device',
                            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit name',
                    onPressed: () => _editName(context, user.name),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // ---- Stats / shortcuts ----
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.favorite_rounded,
                  value: user.favoriteIds.length,
                  label: 'Favorites',
                  onTap: () => context.read<NavigationProvider>().goTo(AppTab.favorites),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  icon: Icons.check_circle_rounded,
                  value: visited.length,
                  label: 'Visited',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  icon: Icons.history_rounded,
                  value: user.recentIds.length,
                  label: 'Viewed',
                ),
              ),
            ],
          ),
          // ---- Visited ----
          const SizedBox(height: 28),
          Text('Visited places', style: text.titleLarge),
          const SizedBox(height: 12),
          if (visited.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.add_task_rounded, color: scheme.secondary),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Mark places as visited from their details page to build your list.',
                        style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final p in visited)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PlaceListTile(
                  place: p,
                  trailing: IconButton(
                    tooltip: 'Remove from visited',
                    onPressed: () => context.read<UserProvider>().toggleVisited(p.id),
                    icon: Icon(Icons.close_rounded, color: scheme.onSurfaceVariant),
                  ),
                ),
              ),
          // ---- Settings ----
          const SizedBox(height: 16),
          Text('Preferences', style: text.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.palette_outlined, color: scheme.onSurfaceVariant),
                          const SizedBox(width: 16),
                          Text('Theme', style: text.bodyLarge),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
                            ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
                            ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.phone_android_rounded)),
                          ],
                          selected: {user.themeMode},
                          onSelectionChanged: (s) => context.read<UserProvider>().setThemeMode(s.first),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.history_toggle_off_rounded),
                  title: const Text('Clear recently viewed'),
                  enabled: user.recentIds.isNotEmpty,
                  onTap: () {
                    context.read<UserProvider>().clearRecent();
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Recently viewed cleared')));
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.replay_rounded),
                  title: const Text('Show intro again next launch'),
                  onTap: () {
                    context.read<UserProvider>().resetOnboarding();
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Intro will show on next launch')));
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('About Yalla Go'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'Yalla Go',
                    applicationVersion: '1.0.0',
                    applicationIcon: const BrandLogo(size: 48),
                    applicationLegalese: 'Restaurants & Cafés Guide\nFind Your Next Favorite Spot.',
                    children: [
                      const SizedBox(height: 16),
                      Text(
                        'Discover restaurants and cafés across ${places.cities.length} Egyptian cities. '
                        'Your profile, favorites and visited places are stored only on this device.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editName(BuildContext context, String current) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(initial: current),
    );
    if (result != null && context.mounted) {
      await context.read<UserProvider>().setName(result);
    }
  }

  Future<void> _changePhoto(BuildContext context) async {
    final user = context.read<UserProvider>();
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            if (user.avatarPath != null)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded),
                title: const Text('Remove photo'),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    if (choice == 'remove') {
      await user.setAvatarPath(null);
      return;
    }

    try {
      final picked = await ImagePicker().pickImage(
        source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 600,
        imageQuality: 85,
      );
      if (picked == null) return;
      // Copy into app storage so the photo survives cache clean-ups.
      final dir = await getApplicationDocumentsDirectory();
      final ext = picked.path.contains('.') ? picked.path.substring(picked.path.lastIndexOf('.')) : '.jpg';
      final target = File('${dir.path}/avatar_${DateTime.now().millisecondsSinceEpoch}$ext');
      await File(picked.path).copy(target.path);
      final old = user.avatarPath;
      await user.setAvatarPath(target.path);
      if (old != null) {
        final oldFile = File(old);
        if (await oldFile.exists()) await oldFile.delete();
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Couldn\'t update your photo')));
      }
    }
  }
}

/// Owns its TextEditingController so it is only disposed once the dialog has
/// fully left the tree (disposing it right after `showDialog` returns crashed
/// while the close animation was still running).
class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Your name'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        maxLength: 30,
        decoration: const InputDecoration(hintText: 'What should we call you?'),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, _controller.text), child: const Text('Save')),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.value, required this.label, this.onTap});

  final IconData icon;
  final int value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: scheme.onPrimaryContainer),
              const SizedBox(height: 6),
              Text('$value', style: text.titleLarge?.copyWith(color: scheme.onPrimaryContainer)),
              Text(label, style: text.bodySmall?.copyWith(color: scheme.onPrimaryContainer)),
            ],
          ),
        ),
      ),
    );
  }
}
