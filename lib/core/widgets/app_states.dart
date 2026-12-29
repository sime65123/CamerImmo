import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/error_messages.dart';

/// État vide : icône dans une pastille teintée, titre, message et action
/// optionnelle.
///
/// Dans un `CustomScrollView`, l'envelopper dans `SliverFillRemaining(
/// hasScrollBody: false, child: …)`. Sous un `RefreshIndicator`, le placer
/// dans une liste défilable (`ListView(physics: const
/// AlwaysScrollableScrollPhysics(), …)`) pour garder le « tirer pour
/// actualiser ».
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.color = AppColors.primary,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final Color color;

  /// Version réduite, pour une section à l'intérieur d'un écran.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final circle = compact ? 64.0 : 88.0;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpacing.lg : AppSpacing.xxl,
          vertical: compact ? AppSpacing.lg : AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: circle,
              height: circle,
              decoration: BoxDecoration(
                color: AppColors.tint(color),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: circle * 0.45, color: color),
            ),
            SizedBox(height: compact ? AppSpacing.sm : AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: compact ? AppText.title : AppText.h3,
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppText.body,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: compact ? AppSpacing.md : AppSpacing.xl),
              FilledButton.icon(
                onPressed: onAction,
                icon: Icon(actionIcon ?? Icons.add_rounded, size: 20),
                label: Text(actionLabel!),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// État d'erreur avec message compréhensible et bouton « Réessayer ».
///
/// Passer l'exception dans [error] : elle est traduite par [friendlyError]
/// (jamais affichée brute).
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    this.error,
    this.title = 'Impossible de charger les données',
    this.message,
    this.onRetry,
    this.compact = false,
  });

  final Object? error;
  final String title;
  final String? message;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = message ??
        (error != null
            ? friendlyError(error!)
            : 'Vérifiez votre connexion internet puis réessayez.');
    final circle = compact ? 64.0 : 88.0;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpacing.lg : AppSpacing.xxl,
          vertical: compact ? AppSpacing.lg : AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: circle,
              height: circle,
              decoration: BoxDecoration(
                color: AppColors.tint(AppColors.error),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.cloud_off_rounded,
                size: circle * 0.45,
                color: AppColors.error,
              ),
            ),
            SizedBox(height: compact ? AppSpacing.sm : AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: compact ? AppText.title : AppText.h3,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(text, textAlign: TextAlign.center, style: AppText.body),
            if (onRetry != null) ...[
              SizedBox(height: compact ? AppSpacing.md : AppSpacing.xl),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: const Text('Réessayer'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Indicateur de chargement centré (pour les cas où un squelette n'a pas de
/// sens, ex. ouverture d'un écran de paiement).
class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.message, this.size = 32});

  final String? message;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: const CircularProgressIndicator(strokeWidth: 3),
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(message!, style: AppText.body, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}
