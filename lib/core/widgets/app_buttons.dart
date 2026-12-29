import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum AppButtonVariant {
  /// Fond vert plein.
  primary,

  /// Contour vert.
  secondary,

  /// Fond teinté discret, texte coloré.
  tonal,

  /// Rouge, pour les actions destructrices.
  danger,

  /// Texte seul.
  ghost,
}

/// Bouton du design system avec état de chargement intégré : pendant
/// [isLoading], il garde sa couleur, affiche un indicateur et ignore les
/// appuis (pas de double envoi).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.expand = true,
    this.height = 54,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final AppButtonVariant variant;

  /// Prend toute la largeur disponible (par défaut). Mettre à false dans une
  /// Row (sinon contrainte de largeur infinie).
  final bool expand;
  final double height;

  /// Couleur principale (par défaut [AppColors.primary], ou
  /// [AppColors.error] pour [AppButtonVariant.danger]).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final base = color ??
        (variant == AppButtonVariant.danger
            ? AppColors.error
            : AppColors.primary);
    final filled = variant == AppButtonVariant.primary ||
        variant == AppButtonVariant.danger;
    final fg = filled ? Colors.white : base;

    final child = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    // Pendant le chargement on garde l'apparence « active ».
    final VoidCallback? tap =
        onPressed == null ? null : (isLoading ? () {} : onPressed);
    final minSize = Size(expand ? double.infinity : 64, height);
    const textStyle = TextStyle(
      fontFamily: AppText.font,
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    final Widget button;
    switch (variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.danger:
        button = ElevatedButton(
          onPressed: tap,
          style: ElevatedButton.styleFrom(
            backgroundColor: base,
            foregroundColor: Colors.white,
            disabledBackgroundColor: base.withValues(alpha: 0.4),
            disabledForegroundColor: Colors.white.withValues(alpha: 0.9),
            minimumSize: minSize,
            elevation: 0,
            shape: shape,
            textStyle: textStyle,
          ),
          child: child,
        );
      case AppButtonVariant.secondary:
        button = OutlinedButton(
          onPressed: tap,
          style: OutlinedButton.styleFrom(
            foregroundColor: base,
            minimumSize: minSize,
            side: BorderSide(
              color: tap == null ? base.withValues(alpha: 0.35) : base,
              width: 1.5,
            ),
            shape: shape,
            textStyle: textStyle,
          ),
          child: child,
        );
      case AppButtonVariant.tonal:
        button = ElevatedButton(
          onPressed: tap,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.tint(base),
            foregroundColor: base,
            disabledBackgroundColor: AppColors.tint(base, 0.06),
            disabledForegroundColor: base.withValues(alpha: 0.5),
            minimumSize: minSize,
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: shape,
            textStyle: textStyle,
          ),
          child: child,
        );
      case AppButtonVariant.ghost:
        button = TextButton(
          onPressed: tap,
          style: TextButton.styleFrom(
            foregroundColor: base,
            minimumSize: minSize,
            shape: shape,
            textStyle: textStyle,
          ),
          child: child,
        );
    }

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: isLoading ? '$label, chargement en cours' : null,
      child: IgnorePointer(ignoring: isLoading, child: button),
    );
  }
}
