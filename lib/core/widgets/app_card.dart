import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Carte de base du design system.
///
/// Surface arrondie avec ombre douce (mode clair) ou fine bordure (mode
/// sombre, où les ombres ne se voient pas). Si [onTap] / [onLongPress] est
/// fourni, la carte affiche l'effet d'encre Material au toucher (au lieu
/// d'un GestureDetector sans retour visuel).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.margin,
    this.radius = AppRadius.md,
    this.color,
    this.gradient,
    this.borderColor,
    this.shadow = true,
    this.clipBehavior = Clip.antiAlias,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double radius;

  /// Couleur de fond (par défaut [AppColors.surface]).
  final Color? color;

  /// Dégradé de fond (prioritaire sur [color]).
  final Gradient? gradient;

  /// Bordure explicite ; par défaut aucune en clair, [AppColors.border] en
  /// sombre.
  final Color? borderColor;
  final bool shadow;
  final Clip clipBehavior;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final side = borderColor != null
        ? BorderSide(color: borderColor!)
        : (AppColors.isDark && gradient == null
            ? BorderSide(color: AppColors.border)
            : BorderSide.none);

    Widget content = padding == null
        ? child
        : Padding(padding: padding!, child: child);

    final tappable = onTap != null || onLongPress != null;
    if (tappable) {
      content = InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: r,
        child: content,
      );
    }

    Widget card = Material(
      color: gradient != null ? Colors.transparent : (color ?? AppColors.surface),
      shape: RoundedRectangleBorder(borderRadius: r, side: side),
      clipBehavior: clipBehavior,
      child: content,
    );

    if (gradient != null) {
      card = DecoratedBox(
        decoration: BoxDecoration(gradient: gradient, borderRadius: r),
        child: card,
      );
    }

    final shadows = shadow ? AppShadows.card : const <BoxShadow>[];
    if (shadows.isNotEmpty) {
      card = DecoratedBox(
        decoration: BoxDecoration(borderRadius: r, boxShadow: shadows),
        child: card,
      );
    }

    if (semanticLabel != null || tappable) {
      card = Semantics(
        button: tappable,
        label: semanticLabel,
        child: card,
      );
    }

    if (margin != null) card = Padding(padding: margin!, child: card);
    return card;
  }
}

/// Pastille d'icône sur fond teinté (en-têtes de cartes, listes de
/// réglages, statistiques…).
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.color = AppColors.primary,
    this.size = 40,
    this.iconSize,
    this.radius,
    this.background,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double? iconSize;

  /// Rayon ; par défaut un carré arrondi (size * 0.3). Mettre `size / 2`
  /// pour un cercle.
  final double? radius;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? AppColors.tint(color),
        borderRadius: BorderRadius.circular(radius ?? size * 0.3),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: color, size: iconSize ?? size * 0.5),
    );
  }
}
