/// Pure business logic for date validation.
/// Mirrors the C# WinForms [Form1.DaysInMonth] and [Form1.IsValidDate] methods.
class DateValidator {
  /// Returns the number of days in the given [month] of the given [year].
  /// Handles leap-year logic for February:
  ///   - divisible by 400 → 29
  ///   - divisible by 100 (but not 400) → 28
  ///   - divisible by 4 (but not 100) → 29
  ///   - otherwise → 28
  static int daysInMonth(int year, int month) {
    switch (month) {
      case 1:
      case 3:
      case 5:
      case 7:
      case 8:
      case 10:
      case 12:
        return 31;
      case 4:
      case 6:
      case 9:
      case 11:
        return 30;
      case 2:
        if (year % 400 == 0) return 29;
        if (year % 100 == 0) return 28;
        if (year % 4 == 0) return 29;
        return 28;
      default:
        return 0;
    }
  }

  /// Checks whether the given [day]/[month]/[year] forms a valid calendar date.
  static bool isValidDate(int year, int month, int day) {
    if (month < 1 || month > 12) return false;
    if (day < 1) return false;
    if (day > daysInMonth(year, month)) return false;
    return true;
  }

  /// Validates Day input text. Returns an error message or null if valid.
  static String? validateDay(String text) {
    if (text.isEmpty) return 'Vui lòng nhập ngày';
    final day = int.tryParse(text);
    if (day == null) return 'Dữ liệu ngày không đúng định dạng!';
    if (day < 1 || day > 31) return 'Ngày phải từ 1 đến 31!';
    return null;
  }

  /// Validates Month input text. Returns an error message or null if valid.
  static String? validateMonth(String text) {
    if (text.isEmpty) return 'Vui lòng nhập tháng';
    final month = int.tryParse(text);
    if (month == null) return 'Dữ liệu tháng không đúng định dạng!';
    if (month < 1 || month > 12) return 'Tháng phải từ 1 đến 12!';
    return null;
  }

  /// Validates Year input text. Returns an error message or null if valid.
  static String? validateYear(String text) {
    if (text.isEmpty) return 'Vui lòng nhập năm';
    final year = int.tryParse(text);
    if (year == null) return 'Dữ liệu năm không đúng định dạng!';
    if (year < 1000 || year > 3000) return 'Năm phải từ 1000 đến 3000!';
    return null;
  }
}
