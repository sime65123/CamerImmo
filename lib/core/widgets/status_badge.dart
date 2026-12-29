import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pastille de statut (« Disponible », « En attente », « Payé »…).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.solid = false,
    this.dense = false,
  });

  final String label;
  final Color color;
  final IconData? icon;

  /// Fond plein (texte blanc) — utile sur une photo.
  final bool solid;
  final bool dense;

  /// Statut d'un bien immobilier (valeurs de la colonne `properties.status`).
  factory StatusBadge.property(String? status, {bool solid = false, bool dense = false}) {
    final (label, color) = propertyStatus(status);
    return StatusBadge(label: label, color: color, solid: solid, dense: dense);
  }

  /// Libellé et couleur d'un statut de bien.
  static (String, Color) propertyStatus(String? status) {
    switch (status) {
      case 'disponible':
        return ('Disponible', AppColors.available);
      case 'loue':
      case 'loué':
        return ('Loué', AppColors.rented);
      case 'maintenance':
      case 'en_maintenance':
        return ('En maintenance', AppColors.maintenance);
      case 'inactif':
      case 'archive':
        return ('Inactif', AppColors.inactive);
      case 'brouillon':
        return ('Brouillon', AppColors.inactive);
      default:
        return (status == null || status.isEmpty ? '—' : _humanize(status), AppColors.inactive);
    }
  }

  /// Libellé et couleur d'un statut de bail (`leases.status`).
  static (String, Color) leaseStatus(String? status) {
    switch (status) {
      case 'en_attente':
        return ('En attente', AppColors.warning);
      case 'actif':
        return ('Actif', AppColors.success);
      case 'resilie':
        return ('Résilié', AppColors.inactive);
      case 'refuse':
      case 'refusee':
        return ('Refusé', AppColors.error);
      case 'termine':
      case 'expire':
        return ('Terminé', AppColors.inactive);
      default:
        return (status == null || status.isEmpty ? '—' : _humanize(status), AppColors.inactive);
    }
  }

  static String _humanize(String raw) {
    final s = raw.replaceAll('_', ' ').trim();
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    // Un peu plus clair en mode sombre pour rester lisible sur fond teinté.
    final fg = solid
        ? Colors.white
        : (AppColors.isDark ? Color.lerp(color, Colors.white, 0.3)! : color);
    final bg = solid ? color : AppColors.tint(color);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 12 : 14, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppText.font,
              fontSize: dense ? 10.5 : 11.5,
              fontWeight: FontWeight.w600,
              color: fg,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
