import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

// ─── Provider contexte actif ──────────────────────────────────────────────────

final activeContextProvider =
    StateNotifierProvider<ActiveContextNotifier, String>((ref) {
  // Se recrée à chaque changement de compte
  ref.watch(authUserIdProvider);
  return ActiveContextNotifier();
});

class ActiveContextNotifier extends StateNotifier<String> {
  ActiveContextNotifier() : super('tenant') {
    _loadFromSupabase();
  }

  Future<void> _loadFromSupabase() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      var profile = await Supabase.instance.client
          .from('profiles')
          .select('active_context, role')
          .eq('id', user.id)
          .maybeSingle();

      // Le rôle choisi à l'inscription est stocké dans les métadonnées de
      // l'utilisateur. Si le profil ne le reflète pas (trigger qui l'ignore),
      // on le synchronise ici.
      final metaRole = user.userMetadata?['role'] as String?;
      final metaContext = user.userMetadata?['active_context'] as String?;
      final dbRole = profile?['role'] as String?;
      const validRoles = ['locataire', 'bailleur', 'les_deux'];

      if (profile != null &&
          metaRole != null &&
          validRoles.contains(metaRole) &&
          dbRole != metaRole) {
        final ctx =
            metaContext ?? (metaRole == 'bailleur' ? 'landlord' : 'tenant');
        try {
          await Supabase.instance.client
              .from('profiles')
              .update({'role': metaRole, 'active_context': ctx})
              .eq('id', user.id);
          profile = {'role': metaRole, 'active_context': ctx};
        } catch (e) {
          debugPrint('Sync role error: $e');
        }
      }

      if (profile != null && mounted) {
        final activeCtx = profile['active_context'] as String? ?? 'tenant';
        final role = profile['role'] as String? ?? 'locataire';
        state = role == 'bailleur' ? 'landlord' : activeCtx;
      }
    } catch (e) {
      debugPrint('Load context error: $e');
    }
  }

  Future<void> setContext(String ctx) async {
    state = ctx;
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      await Supabase.instance.client
          .from('profiles')
          .update({'active_context': ctx}).eq('id', userId);
    } catch (e) {
      debugPrint('Set context error: $e');
    }
  }
}

// ─── Provider index bottom nav ────────────────────────────────────────────────

final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

// ─── Provider messages non lus ────────────────────────────────────────────────

/// Nombre total de messages non lus. Rafraîchi à chaque changement d'onglet
/// et toutes les 60 secondes tant que l'application est ouverte (avant, il
/// n'était calculé qu'une fois par session et le badge restait figé).
final unreadMessagesProvider = FutureProvider<int>((ref) async {
  ref.watch(authUserIdProvider);
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return 0;

  final timer = Timer(const Duration(seconds: 60), ref.invalidateSelf);
  ref.onDispose(timer.cancel);

  try {
    final response = await Supabase.instance.client
        .from('conversations')
        .select('tenant_id, tenant_unread, landlord_unread')
        .or('tenant_id.eq.$userId,landlord_id.eq.$userId');

    var total = 0;
    for (final conv in asMapList(response)) {
      final isTenant = conv['tenant_id'] == userId;
      total += asInt(isTenant ? conv['tenant_unread'] : conv['landlord_unread']);
    }
    return total;
  } catch (e) {
    debugPrint('Unread count error: $e');
    return 0;
  }
});

// ─── MainShell ────────────────────────────────────────────────────────────────

class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  static const List<String> _routes = [
    '/home',
    '/search',
    '/conversations',
    '/analytics',
    '/profile',
  ];

  int _locationToIndex(String location) {
    for (int i = 0; i < _routes.length; i++) {
      if (location.startsWith(_routes[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = _locationToIndex(location);
    final unreadCount = ref.watch(unreadMessagesProvider).value ?? 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle,
      child: Scaffold(
        body: child,
        bottomNavigationBar: _CamerImmoBottomNav(
          currentIndex: currentIndex,
          unreadCount: unreadCount,
          onTap: (index) {
            if (index == currentIndex) return;
            HapticFeedback.selectionClick();
            ref.read(bottomNavIndexProvider.notifier).state = index;
            ref.invalidate(unreadMessagesProvider);
            context.go(_routes[index]);
          },
        ),
      ),
    );
  }
}

// ─── Bottom Navigation ────────────────────────────────────────────────────────

class _CamerImmoBottomNav extends StatelessWidget {
  final int currentIndex;
  final int unreadCount;
  final ValueChanged<int> onTap;

  const _CamerImmoBottomNav({
    required this.currentIndex,
    required this.unreadCount,
    required this.onTap,
  });

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Accueil'),
    (Icons.search_rounded, Icons.manage_search_rounded, 'Recherche'),
    (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'Messages'),
    (Icons.insights_outlined, Icons.insights_rounded, 'Analyses'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: AppColors.isDark
            ? Border(top: BorderSide(color: AppColors.borderLight))
            : null,
        boxShadow: AppColors.isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x14101828),
                  blurRadius: 20,
                  offset: Offset(0, -4),
                ),
              ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavItem(
                    icon: _items[i].$1,
                    activeIcon: _items[i].$2,
                    label: _items[i].$3,
                    isActive: currentIndex == i,
                    badge: i == 2 && unreadCount > 0 ? unreadCount : null,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final int? badge;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primary : AppColors.textTertiary;
    final semanticLabel =
        badge != null ? '$label, $badge message${badge! > 1 ? 's' : ''} non lu${badge! > 1 ? 's' : ''}' : label;

    return Semantics(
      selected: isActive,
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: AppDurations.normal,
                curve: Curves.easeOutCubic,
                width: isActive ? 60 : 44,
                height: 32,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.tint(AppColors.primary, 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: AppDurations.fast,
                      child: Icon(
                        isActive ? activeIcon : icon,
                        key: ValueKey(isActive),
                        color: color,
                        size: 24,
                      ),
                    ),
                    if (badge != null)
                      Positioned(
                        top: -2,
                        right: isActive ? 10 : 2,
                        child: Container(
                          constraints:
                              const BoxConstraints(minWidth: 18, minHeight: 18),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius:
                                BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: AppColors.surface,
                              width: 2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            badge! > 9 ? '9+' : '$badge',
                            style: const TextStyle(
                              fontFamily: AppText.font,
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: TextStyle(
                  fontFamily: AppText.font,
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
