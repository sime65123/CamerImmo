import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

// En Riverpod 2.x, keepAlive() n'existe que sur AutoDisposeRef.
// ignore: deprecated_member_use
extension CacheForExtension on AutoDisposeRef<Object?> {
  /// Garde le résultat d'un provider `.autoDispose` en mémoire pendant
  /// [duration] après que plus aucun écran ne l'écoute.
  ///
  /// Revenir sur un écran dans ce délai réutilise les données (pas de
  /// rechargement ni de flash de chargement) ; au-delà, elles sont libérées
  /// et rechargées à la prochaine visite, ce qui évite d'afficher des
  /// données périmées indéfiniment et de garder en mémoire chaque bien
  /// consulté.
  void cacheFor(Duration duration) {
    final link = keepAlive();
    final timer = Timer(duration, link.close);
    onDispose(timer.cancel);
  }
}
