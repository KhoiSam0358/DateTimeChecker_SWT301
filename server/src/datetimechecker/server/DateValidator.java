package datetimechecker.server;

final class DateValidator {
    private DateValidator() {
    }

    static int daysInMonth(short year, byte month) {
        return switch (month) {
            case 1, 3, 5, 7, 8, 10, 12 -> 31;
            case 4, 6, 9, 11 -> 30;
            case 2 -> isLeapYear(year) ? 29 : 28;
            default -> 0;
        };
    }

    static boolean isValidDate(short year, byte month, byte day) {
        return month >= 1
                && month <= 12
                && day >= 1
                && day <= daysInMonth(year, month);
    }

    static CheckResult check(String dayValue, String monthValue, String yearValue) {
        Integer day = parseInteger(dayValue);
        Integer month = parseInteger(monthValue);
        Integer year = parseInteger(yearValue);

        if (day == null || month == null || year == null) {
            return new CheckResult(false, "Please enter day, month, and year as whole numbers.");
        }

        if (year < 1000 || year > 3000) {
            return new CheckResult(false, "Year must be from 1000 to 3000.");
        }

        if (month < 1 || month > 12) {
            return new CheckResult(false, "Month must be from 1 to 12.");
        }

        int maxDay = daysInMonth(year.shortValue(), month.byteValue());
        if (day < 1 || day > maxDay) {
            return new CheckResult(false, "Day must be from 1 to " + maxDay + " for month " + month + "/" + year + ".");
        }

        return new CheckResult(true, day + "/" + month + "/" + year + " is a valid date.");
    }

    private static Integer parseInteger(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }

        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException exception) {
            return null;
        }
    }

    private static boolean isLeapYear(short year) {
        return year % 400 == 0 || (year % 4 == 0 && year % 100 != 0);
    }

    record CheckResult(boolean valid, String message) {
    }
}
