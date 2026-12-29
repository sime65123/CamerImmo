import 'package:camerimmo/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

const nbsp = ' ';

void main() {
  group('conversion sûre', () {
    test('asDouble accepte int, double, chaîne et null', () {
      expect(asDouble(150000), 150000.0);
      expect(asDouble(12.5), 12.5);
      expect(asDouble('12,5'), 12.5);
      expect(asDouble(' 42 '), 42.0);
      expect(asDouble(null), 0);
      expect(asDouble('abc', -1), -1);
    });

    test('asInt arrondit et tolère les chaînes', () {
      expect(asInt(3), 3);
      expect(asInt(3.6), 4);
      expect(asInt('7'), 7);
      expect(asInt('7.4'), 7);
      expect(asInt(null, 9), 9);
    });

    test('asDateTime lit les dates ISO de Supabase', () {
      final d = asDateTime('2026-03-12');
      expect(d, isNotNull);
      expect(d!.year, 2026);
      expect(d.month, 3);
      expect(d.day, 12);
      expect(asDateTime(''), isNull);
      expect(asDateTime('pas une date'), isNull);
    });

    test('asMapList ignore les éléments non conformes', () {
      final list = asMapList([
        {'id': 1},
        'x',
        {'id': 2},
      ]);
      expect(list.length, 2);
      expect(list.last['id'], 2);
      expect(asMapList(null), isEmpty);
    });
  });

  group('Fmt', () {
    test('number groupe les milliers avec des espaces insécables', () {
      expect(Fmt.number(1500000), '1${nbsp}500${nbsp}000');
      expect(Fmt.number(950), '950');
      expect(Fmt.number(-2500), '-2${nbsp}500');
      expect(Fmt.number(12.5, decimals: 1), '12,5');
      expect(Fmt.number(-0.2), '0');
      expect(Fmt.number(null), '0');
    });

    test('price ajoute la devise', () {
      expect(Fmt.price(150000), '150${nbsp}000${nbsp}FCFA');
      expect(Fmt.price('75000', withCurrency: false), '75${nbsp}000');
    });

    test('compact abrège les montants', () {
      expect(Fmt.compact(950), '950');
      expect(Fmt.compact(150000), '150k');
      expect(Fmt.compact(1500000), '1,5M');
      expect(Fmt.compact(999999), '1M');
      expect(Fmt.compact(2000000000), '2Md');
      expect(Fmt.compact(250000, withCurrency: true), '250k${nbsp}FCFA');
    });

    test('dates en français', () {
      final d = DateTime(2026, 3, 12, 14, 5);
      expect(Fmt.date(d), '12 mars 2026');
      expect(Fmt.dateNumeric(d), '12/03/2026');
      expect(Fmt.monthYear(d), 'mars 2026');
      expect(Fmt.time(d), '14:05');
      expect(Fmt.dateTime(d), '12 mars 2026 à 14:05');
      expect(Fmt.date(null), '—');
    });

    test('relative', () {
      final now = DateTime(2026, 3, 12, 15, 0);
      expect(Fmt.relative(now.subtract(const Duration(seconds: 20)), now: now),
          "à l'instant");
      expect(Fmt.relative(now.subtract(const Duration(minutes: 5)), now: now),
          'il y a 5 min');
      expect(Fmt.relative(now.subtract(const Duration(hours: 3)), now: now),
          'il y a 3 h');
      expect(Fmt.relative(DateTime(2026, 3, 11, 20), now: now), 'hier');
      expect(Fmt.relative(DateTime(2026, 3, 8), now: now), 'il y a 4 j');
      expect(Fmt.relative(DateTime(2026, 1, 2), now: now), '2 janvier');
    });

    test('chatTimestamp', () {
      final now = DateTime(2026, 3, 12, 15, 0);
      expect(Fmt.chatTimestamp(DateTime(2026, 3, 12, 9, 7), now: now), '09:07');
      expect(Fmt.chatTimestamp(DateTime(2026, 3, 11, 9, 7), now: now), 'Hier');
      expect(Fmt.chatTimestamp(DateTime(2026, 2, 1), now: now), '01/02');
    });

    test('phone formate les numéros camerounais', () {
      expect(Fmt.phone('690123456'), '+237 6 90 12 34 56');
      expect(Fmt.phone('+237 690 12 34 56'), '+237 6 90 12 34 56');
      expect(Fmt.phone('123'), '123');
    });
  });
}
