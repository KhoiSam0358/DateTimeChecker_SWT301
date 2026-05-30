import 'package:flutter_test/flutter_test.dart';
import 'package:date_time_checker/logic/date_validator.dart';

/// Unit tests mirroring the C# NUnit test suite (UnitTest1.cs).
void main() {
  // ── DaysInMonth – Months with 31 days ──────────────────────────────────
  group('DaysInMonth - 31-day months', () {
    for (final month in [1, 3, 5, 7, 8, 10, 12]) {
      test('Month $month has 31 days', () {
        expect(DateValidator.daysInMonth(2024, month), 31);
      });
    }
  });

  // ── DaysInMonth – Months with 30 days ──────────────────────────────────
  group('DaysInMonth - 30-day months', () {
    for (final month in [4, 6, 9, 11]) {
      test('Month $month has 30 days', () {
        expect(DateValidator.daysInMonth(2024, month), 30);
      });
    }
  });

  // ── DaysInMonth – February leap year logic ─────────────────────────────
  group('DaysInMonth - February leap year', () {
    test('Year 2000 (÷400) → 29 days', () {
      expect(DateValidator.daysInMonth(2000, 2), 29);
    });
    test('Year 1900 (÷100, not ÷400) → 28 days', () {
      expect(DateValidator.daysInMonth(1900, 2), 28);
    });
    test('Year 2024 (÷4, not ÷100) → 29 days', () {
      expect(DateValidator.daysInMonth(2024, 2), 29);
    });
    test('Year 2023 (not ÷4) → 28 days', () {
      expect(DateValidator.daysInMonth(2023, 2), 28);
    });
    test('Year 1600 (÷400) → 29 days', () {
      expect(DateValidator.daysInMonth(1600, 2), 29);
    });
    test('Year 2100 (÷100, not ÷400) → 28 days', () {
      expect(DateValidator.daysInMonth(2100, 2), 28);
    });
  });

  // ── DaysInMonth – Invalid month ────────────────────────────────────────
  group('DaysInMonth - Invalid month', () {
    test('Month 0 → 0', () {
      expect(DateValidator.daysInMonth(2024, 0), 0);
    });
    test('Month 13 → 0', () {
      expect(DateValidator.daysInMonth(2024, 13), 0);
    });
  });

  // ── IsValidDate – Valid dates ──────────────────────────────────────────
  group('IsValidDate - valid dates', () {
    test('15/6/2024 normal date', () {
      expect(DateValidator.isValidDate(2024, 6, 15), isTrue);
    });
    test('1/1/2024 first day of year', () {
      expect(DateValidator.isValidDate(2024, 1, 1), isTrue);
    });
    test('31/12/2024 last day of year', () {
      expect(DateValidator.isValidDate(2024, 12, 31), isTrue);
    });
    test('29/2/2000 leap year (÷400)', () {
      expect(DateValidator.isValidDate(2000, 2, 29), isTrue);
    });
    test('29/2/2024 leap year (÷4)', () {
      expect(DateValidator.isValidDate(2024, 2, 29), isTrue);
    });
    test('28/2/2023 non-leap year', () {
      expect(DateValidator.isValidDate(2023, 2, 28), isTrue);
    });
    test('30/4/2024 last day of April', () {
      expect(DateValidator.isValidDate(2024, 4, 30), isTrue);
    });
    test('31/1/2024 last day of January', () {
      expect(DateValidator.isValidDate(2024, 1, 31), isTrue);
    });
  });

  // ── IsValidDate – Invalid dates ────────────────────────────────────────
  group('IsValidDate - invalid dates', () {
    test('29/2/2023 non-leap year', () {
      expect(DateValidator.isValidDate(2023, 2, 29), isFalse);
    });
    test('29/2/1900 (÷100, not ÷400)', () {
      expect(DateValidator.isValidDate(1900, 2, 29), isFalse);
    });
    test('30/2/2024 Feb never has 30', () {
      expect(DateValidator.isValidDate(2024, 2, 30), isFalse);
    });
    test('31/4/2024 April has 30', () {
      expect(DateValidator.isValidDate(2024, 4, 31), isFalse);
    });
    test('31/6/2024 June has 30', () {
      expect(DateValidator.isValidDate(2024, 6, 31), isFalse);
    });
    test('31/11/2024 November has 30', () {
      expect(DateValidator.isValidDate(2024, 11, 31), isFalse);
    });
    test('Day 0 invalid', () {
      expect(DateValidator.isValidDate(2024, 1, 0), isFalse);
    });
    test('Month 0 invalid', () {
      expect(DateValidator.isValidDate(2024, 0, 15), isFalse);
    });
    test('Month 13 invalid', () {
      expect(DateValidator.isValidDate(2024, 13, 15), isFalse);
    });
  });

  // ── Boundary value tests ──────────────────────────────────────────────
  group('Boundary values', () {
    test('Min year 1000', () {
      expect(DateValidator.isValidDate(1000, 1, 1), isTrue);
    });
    test('Max year 3000', () {
      expect(DateValidator.isValidDate(3000, 12, 31), isTrue);
    });
  });

  // ── Validator text helpers ─────────────────────────────────────────────
  group('Validator helpers', () {
    test('validateDay empty → error', () {
      expect(DateValidator.validateDay(''), isNotNull);
    });
    test('validateDay "abc" → format error', () {
      expect(DateValidator.validateDay('abc'), isNotNull);
    });
    test('validateDay "0" → range error', () {
      expect(DateValidator.validateDay('0'), isNotNull);
    });
    test('validateDay "15" → null (valid)', () {
      expect(DateValidator.validateDay('15'), isNull);
    });
    test('validateMonth "13" → range error', () {
      expect(DateValidator.validateMonth('13'), isNotNull);
    });
    test('validateYear "999" → range error', () {
      expect(DateValidator.validateYear('999'), isNotNull);
    });
    test('validateYear "2024" → null (valid)', () {
      expect(DateValidator.validateYear('2024'), isNull);
    });
  });
}
