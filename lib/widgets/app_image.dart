import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shows a bundled asset image. When the asset is missing (e.g. photos not yet
/// added to `assets/images/...`) it falls back to a soft branded gradient with
/// an icon, so every screen still looks finished.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.path,
    this.icon = Icons.restaurant_rounded,
    this.label,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.iconSize = 40,
  });

  final String path;
  final IconData icon;
  final String? label;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final Widget image = path.isEmpty
        ? _Placeholder(seed: label ?? path, icon: icon, label: label, iconSize: iconSize)
        : Image.asset(
            path,
            fit: fit,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, _, _) =>
                _Placeholder(seed: path, icon: icon, label: label, iconSize: iconSize),
          );
    if (borderRadius == null) return image;
    return ClipRRect(borderRadius: borderRadius!, child: image);
  }
}

/// Image from the device file system (used for the optional profile photo).
class FileAvatar extends StatelessWidget {
  const FileAvatar({super.key, required this.path, required this.fallbackText, this.radius = 44});

  final String? path;
  final String fallbackText;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final file = path == null ? null : File(path!);
    final hasFile = file != null && file.existsSync();
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      foregroundImage: hasFile ? FileImage(file) : null,
      child: Text(
        fallbackText.isEmpty ? '?' : fallbackText.characters.first.toUpperCase(),
        style: TextStyle(
          fontSize: radius * 0.8,
          fontWeight: FontWeight.w800,
          color: scheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.seed, required this.icon, this.label, required this.iconSize});

  final String seed;
  final IconData icon;
  final String? label;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final gradients = AppColors.placeholderGradients;
    final colors = gradients[seed.hashCode.abs() % gradients.length];
    final dark = colors.last == AppColors.deepPlum;
    final fg = (dark ? AppColors.warmCream : AppColors.deepPlum).withValues(alpha: 0.55);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -iconSize * 0.4,
            bottom: -iconSize * 0.4,
            child: Icon(icon, size: iconSize * 2.6, color: fg.withValues(alpha: 0.12)),
          ),
          Center(child: Icon(icon, size: iconSize, color: fg)),
        ],
      ),
    );
  }
}
