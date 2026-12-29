import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Transforme une exception (réseau, Supabase Auth / Postgrest / Storage…)
/// en message clair, en français, affichable à l'utilisateur.
///
/// Le détail technique est écrit dans la console en mode debug uniquement.
String friendlyError(Object error, {String? fallback}) {
  if (kDebugMode) debugPrint('⚠️ $error');
  final generic = fallback ?? 'Une erreur est survenue. Veuillez réessayer.';
  final raw = error.toString();
  final lower = raw.toLowerCase();

  if (_isNetworkError(lower)) {
    return 'Pas de connexion internet. Vérifiez votre réseau puis réessayez.';
  }
  if (error is TimeoutException || lower.contains('timeout')) {
    return 'Le serveur met trop de temps à répondre. Réessayez dans un instant.';
  }

  if (error is AuthException) {
    return _authMessage(error) ?? generic;
  }

  if (error is PostgrestException) {
    switch (error.code) {
      case '42501':
        return "Vous n'avez pas l'autorisation d'effectuer cette action.";
      case '23505':
        return 'Cet élément existe déjà.';
      case '23503':
        return 'Cet élément est lié à des données introuvables.';
      case 'PGRST116':
        return 'Élément introuvable.';
    }
    if (lower.contains('row-level security') ||
        lower.contains('permission denied')) {
      return "Vous n'avez pas l'autorisation d'effectuer cette action.";
    }
    return generic;
  }

  if (error is StorageException) {
    final status = error.statusCode ?? '';
    if (status == '413' || lower.contains('too large') ||
        lower.contains('maximum allowed size')) {
      return 'Fichier trop volumineux.';
    }
    if (status == '403' || lower.contains('row-level security')) {
      return "Envoi du fichier refusé (autorisation manquante).";
    }
    return "L'envoi du fichier a échoué. Réessayez.";
  }

  return generic;
}

bool _isNetworkError(String lower) =>
    lower.contains('socketexception') ||
    lower.contains('failed host lookup') ||
    lower.contains('network is unreachable') ||
    lower.contains('connection refused') ||
    lower.contains('connection reset') ||
    lower.contains('connection closed') ||
    lower.contains('clientexception') ||
    lower.contains('xmlhttprequest error') ||
    lower.contains('failed to fetch') ||
    lower.contains('handshakeexception');

String? _authMessage(AuthException e) {
  final m = e.message.toLowerCase();
  final code = e.code ?? '';
  if (code == 'invalid_credentials' || m.contains('invalid login credentials')) {
    return 'E-mail ou mot de passe incorrect.';
  }
  if (code == 'email_not_confirmed' || m.contains('email not confirmed')) {
    return "Votre adresse e-mail n'est pas encore confirmée.";
  }
  if (code == 'user_already_exists' ||
      code == 'email_exists' ||
      m.contains('already registered') ||
      m.contains('already been registered')) {
    return 'Un compte existe déjà avec cette adresse e-mail.';
  }
  if (code == 'weak_password' || m.contains('password should be')) {
    return 'Mot de passe trop faible : au moins 6 caractères.';
  }
  if (code == 'over_email_send_rate_limit' ||
      code == 'over_request_rate_limit' ||
      code == 'over_sms_send_rate_limit' ||
      m.contains('rate limit') ||
      m.contains('too many requests') ||
      e.statusCode == '429') {
    return 'Trop de tentatives. Patientez quelques minutes puis réessayez.';
  }
  if (code == 'same_password' || m.contains('different from the old')) {
    return "Le nouveau mot de passe doit être différent de l'ancien.";
  }
  if (code == 'otp_expired' || m.contains('token has expired') ||
      m.contains('otp has expired')) {
    return 'Code expiré. Demandez-en un nouveau.';
  }
  if (m.contains('invalid') && (m.contains('otp') || m.contains('token'))) {
    return 'Code invalide. Vérifiez-le puis réessayez.';
  }
  if (m.contains('unable to validate email') || m.contains('invalid email')) {
    return 'Adresse e-mail invalide.';
  }
  if (code == 'signup_disabled' || m.contains('signups not allowed')) {
    return 'Les inscriptions sont momentanément désactivées.';
  }
  if (code == 'session_not_found' || code == 'refresh_token_not_found' ||
      m.contains('session') && m.contains('missing')) {
    return 'Votre session a expiré. Reconnectez-vous.';
  }
  if (m.contains('phone')) {
    return "L'envoi du SMS a échoué. Vérifiez le numéro ou réessayez plus tard.";
  }
  return null;
}
