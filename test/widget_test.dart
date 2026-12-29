import 'package:camerimmo/core/theme/app_theme.dart';
import 'package:camerimmo/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {bool dark = false}) {
  AppColors.isDark = dark;
  return MaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Scaffold(body: child),
  );
}

void main() {
  tearDown(() => AppColors.isDark = false);

  testWidgets('AppEmptyState affiche le titre, le message et l\'action',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(_wrap(AppEmptyState(
      icon: Icons.home_work_outlined,
      title: 'Aucun bien',
      message: 'Publiez votre premier bien.',
      actionLabel: 'Publier',
      onAction: () => tapped = true,
    )));

    expect(find.text('Aucun bien'), findsOneWidget);
    expect(find.text('Publiez votre premier bien.'), findsOneWidget);
    await tester.tap(find.text('Publier'));
    expect(tapped, isTrue);
  });

  testWidgets('AppErrorState traduit l\'erreur et propose de réessayer',
      (tester) async {
    var retried = 0;
    await tester.pumpWidget(_wrap(AppErrorState(
      error: Exception('SocketException: Failed host lookup'),
      onRetry: () => retried++,
    )));

    expect(find.textContaining('Pas de connexion internet'), findsOneWidget);
    expect(find.textContaining('SocketException'), findsNothing);
    await tester.tap(find.text('Réessayer'));
    expect(retried, 1);
  });

  testWidgets('AppButton ignore les appuis pendant le chargement',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(Padding(
      padding: const EdgeInsets.all(16),
      child: AppButton(
        label: 'Envoyer',
        isLoading: true,
        onPressed: () => taps++,
      ),
    )));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(AppButton), warnIfMissed: false);
    expect(taps, 0);
  });

  testWidgets('StatusBadge.property traduit les statuts', (tester) async {
    await tester.pumpWidget(_wrap(Column(children: [
      StatusBadge.property('disponible'),
      StatusBadge.property('loue'),
    ])));
    expect(find.text('Disponible'), findsOneWidget);
    expect(find.text('Loué'), findsOneWidget);
  });

  testWidgets('AppCard réagit au toucher et suit le mode sombre',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(
      AppCard(onTap: () => taps++, child: const Text('Carte')),
      dark: true,
    ));
    await tester.tap(find.text('Carte'));
    expect(taps, 1);
    expect(find.byType(InkWell), findsOneWidget);
  });

  testWidgets('AppAvatar affiche les initiales sans photo', (tester) async {
    await tester.pumpWidget(_wrap(const AppAvatar(name: 'Marc Nguemo')));
    expect(find.text('MN'), findsOneWidget);
  });

  test('les deux thèmes se construisent', () {
    expect(AppTheme.lightTheme.brightness, Brightness.light);
    expect(AppTheme.darkTheme.brightness, Brightness.dark);
    expect(AppTheme.darkTheme.scaffoldBackgroundColor,
        isNot(AppTheme.lightTheme.scaffoldBackgroundColor));
  });
}
