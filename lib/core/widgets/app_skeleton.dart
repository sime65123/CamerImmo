import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_theme.dart';

/// Effet de brillance animé appliqué à un groupe de [SkeletonBox].
///
/// Envelopper TOUT le squelette d'un écran dans un seul [AppShimmer]
/// (une seule animation) plutôt qu'un shimmer par boîte.
class AppShimmer extends StatelessWidget {
  const AppShimmer({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      enabled: enabled,
      period: const Duration(milliseconds: 1400),
      baseColor: AppColors.isDark
          ? const Color(0xFF243044)
          : const Color(0xFFE6EAEF),
      highlightColor: AppColors.isDark
          ? const Color(0xFF34445C)
          : const Color(0xFFF7F9FB),
      child: child,
    );
  }
}

/// Bloc gris de squelette (texte, image, avatar…). Visible même sans
/// [AppShimmer].
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 14,
    this.radius = AppRadius.xs,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: circle ? height : width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// Squelette générique de liste de cartes (image + deux lignes de texte).
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.itemCount = 4,
    this.imageSize = 76,
    this.showImage = true,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.screen,
      AppSpacing.md,
      AppSpacing.screen,
      AppSpacing.md,
    ),
    this.scrollable = true,
  });

  final int itemCount;
  final double imageSize;
  final bool showImage;
  final EdgeInsetsGeometry padding;

  /// Mettre à false dans une zone déjà défilable (sliver, Column…).
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final items = List.generate(
      itemCount,
      (_) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: AppDecorations.card(shadow: false),
          child: Row(
            children: [
              if (showImage) ...[
                SkeletonBox(
                  width: imageSize,
                  height: imageSize,
                  radius: AppRadius.sm,
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 160, height: 14),
                    SizedBox(height: 10),
                    SkeletonBox(width: 110, height: 12),
                    SizedBox(height: 10),
                    SkeletonBox(width: 80, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final content = AppShimmer(
      child: Column(mainAxisSize: MainAxisSize.min, children: items),
    );

    if (!scrollable) {
      return Padding(padding: padding, child: content);
    }
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      child: content,
    );
  }
}
