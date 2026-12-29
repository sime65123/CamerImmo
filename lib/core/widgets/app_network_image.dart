import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

bool _isHttpUrl(String? url) {
  final u = url?.trim() ?? '';
  return u.startsWith('http://') || u.startsWith('https://');
}

/// Taille de décodage en pixels physiques, pour ne pas décoder en mémoire
/// une photo de 4000 px affichée dans une vignette de 80 px.
int _decodeWidth(BuildContext context, double? width, double? height) {
  final dpr = MediaQuery.devicePixelRatioOf(context);
  final screenW = MediaQuery.sizeOf(context).width;
  final w = (width != null && width.isFinite) ? width : screenW;
  final h = (height != null && height.isFinite) ? height : 0.0;
  // Avec BoxFit.cover, une photo paysage dans une boîte haute doit être
  // plus large que la boîte : on prend une marge sur la hauteur.
  final base = math.max(w, h * 1.5);
  return (base * dpr).round().clamp(96, 2048);
}

/// Image réseau mise en cache (disque + mémoire), redimensionnée au
/// décodage, avec un fond neutre pendant le chargement et une icône si
/// l'URL est absente ou cassée.
///
/// À utiliser à la place de `Image.network`.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholderIcon = Icons.image_outlined,
    this.cacheWidth,
    this.alignment = Alignment.center,
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  /// Icône affichée sans image (ex. Icons.home_work_outlined pour un bien).
  final IconData placeholderIcon;

  /// Largeur de décodage forcée (pixels physiques). Calculée sinon.
  final int? cacheWidth;
  final Alignment alignment;

  /// Fournisseur d'image en cache (pour DecorationImage, CircleAvatar…).
  static ImageProvider provider(String url, {int? maxWidth}) =>
      CachedNetworkImageProvider(url, maxWidth: maxWidth);

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (!_isHttpUrl(url)) {
      child = _ImagePlaceholder(
        icon: placeholderIcon,
        width: width,
        height: height,
      );
    } else {
      child = CachedNetworkImage(
        imageUrl: url!.trim(),
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        memCacheWidth: cacheWidth ?? _decodeWidth(context, width, height),
        fadeInDuration: AppDurations.normal,
        fadeOutDuration: Duration.zero,
        placeholder: (_, __) => _ImagePlaceholder(
          icon: placeholderIcon,
          width: width,
          height: height,
          showIcon: false,
        ),
        errorWidget: (_, __, ___) => _ImagePlaceholder(
          icon: Icons.broken_image_outlined,
          width: width,
          height: height,
        ),
      );
    }
    if (borderRadius != null) {
      child = ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({
    required this.icon,
    this.width,
    this.height,
    this.showIcon = true,
  });

  final IconData icon;
  final double? width;
  final double? height;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final finiteW = width != null && width!.isFinite ? width! : null;
    final finiteH = height != null && height!.isFinite ? height! : null;
    final shortest = [finiteW, finiteH].whereType<double>().fold<double?>(
          null,
          (a, b) => a == null ? b : math.min(a, b),
        );
    final iconSize = ((shortest ?? 80) * 0.32).clamp(16.0, 44.0);
    return Container(
      width: width,
      height: height,
      color: AppColors.surfaceVariant,
      alignment: Alignment.center,
      child: showIcon
          ? Icon(icon, size: iconSize, color: AppColors.textHint)
          : null,
    );
  }
}

/// Avatar rond : photo en cache si disponible, sinon initiales du nom (ou
/// une icône).
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.url,
    this.name,
    this.size = 44,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderWidth = 0,
  });

  final String? url;
  final String? name;
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final double borderWidth;

  /// « Marc Nguemo » → « MN », « marc » → « M ».
  static String initials(String? name) {
    final parts = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.primaryLight;
    final fg = foregroundColor ?? AppColors.primary;
    final text = initials(name);

    Widget fallback = Container(
      width: size,
      height: size,
      color: bg,
      alignment: Alignment.center,
      child: text.isEmpty
          ? Icon(Icons.person_rounded, color: fg, size: size * 0.55)
          : Text(
              text,
              style: TextStyle(
                fontFamily: AppText.font,
                fontSize: size * 0.36,
                fontWeight: FontWeight.w600,
                color: fg,
                height: 1,
              ),
            ),
    );

    Widget content = fallback;
    if (_isHttpUrl(url)) {
      final dpr = MediaQuery.devicePixelRatioOf(context);
      content = CachedNetworkImage(
        imageUrl: url!.trim(),
        width: size,
        height: size,
        fit: BoxFit.cover,
        memCacheWidth: (size * dpr).round().clamp(48, 512),
        fadeInDuration: AppDurations.fast,
        placeholder: (_, __) => fallback,
        errorWidget: (_, __, ___) => fallback,
      );
    }

    return Container(
      width: size,
      height: size,
      // Bordure dessinée au premier plan pour ne pas être masquée par la
      // photo.
      foregroundDecoration: borderWidth > 0
          ? BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: borderColor ?? AppColors.surface,
                width: borderWidth,
              ),
            )
          : null,
      child: ClipOval(child: content),
    );
  }
}
