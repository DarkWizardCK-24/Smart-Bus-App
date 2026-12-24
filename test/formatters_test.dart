import 'package:flutter_test/flutter_test.dart';
import 'package:smartbus/core/utils/formatters.dart';

void main() {
  group('money (paise → ₹)', () {
    test('whole rupees drop decimals', () {
      expect(Fmt.money(12000), '₹120');
      expect(Fmt.money(0), '₹0');
    });
    test('fractional rupees keep two decimals', () {
      expect(Fmt.money(12050), '₹120.50');
      expect(Fmt.money(5), '₹0.05');
    });
    test('Indian digit grouping', () {
      expect(Fmt.money(12345600), '₹1,23,456');
    });
    test('null renders a dash', () => expect(Fmt.money(null), '—'));
  });

  group('IST times', () {
    test('offset timestamps render in IST', () {
      expect(Fmt.time(DateTime.parse('2026-12-15T07:25:00+05:30')), '07:25');
      // Same instant expressed in UTC (backend sometimes sends +00:00).
      expect(Fmt.time(DateTime.parse('2026-12-15T01:55:00+00:00')), '07:25');
      expect(Fmt.time12(DateTime.parse('2026-12-15T13:05:00+05:30')), '1:05 PM');
    });
    test('date rolls over in IST', () {
      final utcLate = DateTime.parse('2026-12-14T20:00:00Z'); // 01:30 IST next day
      expect(Fmt.date(utcLate), '15 Dec 2026');
      expect(Fmt.todayIst(utcLate), DateTime(2026, 12, 15));
    });
    test('service date formatting', () {
      expect(Fmt.serviceDate('2026-12-15'), 'Tue, 15 Dec 2026');
    });
    test('UTC ISO string carries an explicit offset', () {
      final s = Fmt.isoUtcWithOffset(DateTime.parse('2026-12-15T07:25:00+05:30'));
      expect(s, '2026-12-15T01:55:00.000+00:00');
    });
  });

  group('other formats', () {
    test('duration', () {
      expect(Fmt.duration(110), '1h 50m');
      expect(Fmt.duration(45), '45m');
      expect(Fmt.duration(120), '2h');
    });
    test('distance', () {
      expect(Fmt.distance(90000), '90 km');
      expect(Fmt.distance(1500), '1.5 km');
      expect(Fmt.distance(800), '800 m');
    });
    test('ago', () {
      expect(Fmt.ago(2), 'just now');
      expect(Fmt.ago(42), '42s ago');
      expect(Fmt.ago(250), '4m ago');
    });
  });

  group('validity window', () {
    test('same IST day shows one date', () {
      expect(Fmt.window(DateTime.utc(2026, 12, 14, 16, 50), DateTime.utc(2026, 12, 14, 18, 20)),
          '22:20 – 23:50, 14 Dec 2026');
    });
    test('crossing midnight shows both dates', () {
      expect(Fmt.window(DateTime.utc(2026, 12, 14, 16, 50), DateTime.utc(2026, 12, 14, 21, 30)),
          '14 Dec, 22:20 – 15 Dec 2026, 03:00');
    });
  });
}
