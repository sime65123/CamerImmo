import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

/// Instance de SharedPreferences chargée une seule fois au démarrage
/// (voir `main.dart`, qui surcharge ce provider).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider doit être surchargé dans main()',
  ),
);

/// Clés de préférences locales.
class PrefKeys {
  PrefKeys._();
  static const darkMode = 'dark_mode';
  static const onboardingSeen = 'onboarding_seen';
}

/// Mode sombre, persistant entre deux lancements.
final darkModeProvider =
    NotifierProvider<DarkModeNotifier, bool>(DarkModeNotifier.new);

class DarkModeNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).getBool(PrefKeys.darkMode) ?? false;

  /// Active / désactive le mode sombre et l'enregistre.
  void set(bool value) {
    if (value == state) return;
    AppColors.isDark = value;
    state = value;
    ref.read(sharedPreferencesProvider).setBool(PrefKeys.darkMode, value);
  }

  void toggle() => set(!state);
}

/// L'utilisateur a-t-il déjà vu l'introduction ?
bool onboardingSeen(SharedPreferences prefs) =>
    prefs.getBool(PrefKeys.onboardingSeen) ?? false;

/// À appeler quand l'introduction est terminée ou passée.
Future<void> markOnboardingSeen(SharedPreferences prefs) =>
    prefs.setBool(PrefKeys.onboardingSeen, true);
