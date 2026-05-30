package datetimechecker.desktop;

final class DateValidator {
    private DateValidator() {
    }

    static byte daysInMonth(short year, byte month) {
        return switch (month) {
            case 1, 3, 5, 7, 8, 10, 12 -> 31;
            case 4, 6, 9, 11 -> 30;
            case 2 -> isLeapYear(year) ? (byte) 29 : (byte) 28;
            default -> 0;
        };
    }

    static boolean isValidDate(short year, byte month, byte day) {
        return month >= 1
                && month <= 12
                && day >= 1
                && day <= daysInMonth(year, month);
    }

    static FieldValidationResult validateField(
            String fieldName,
            String value,
            int minimum,
            int maximum) {
        short number;
        try {
            number = Short.parseShort(value.trim());
        } catch (NumberFormatException exception) {
            return FieldValidationResult.invalidFormat(
                    "Input data for " + fieldName + " is incorrect format!");
        }

        if (number < minimum || number > maximum) {
            return FieldValidationResult.outOfRange(
                    "Input data for " + fieldName + " is out of range!");
        }

        return FieldValidationResult.valid(number);
    }

    private static boolean isLeapYear(short year) {
        return year % 400 == 0 || (year % 4 == 0 && year % 100 != 0);
    }
}

enum FieldValidationStatus {
    VALID,
    INVALID_FORMAT,
    OUT_OF_RANGE
}

record FieldValidationResult(
        FieldValidationStatus status,
        short value,
        String message) {
    static FieldValidationResult valid(short value) {
        return new FieldValidationResult(FieldValidationStatus.VALID, value, "");
    }

    static FieldValidationResult invalidFormat(String message) {
        return new FieldValidationResult(FieldValidationStatus.INVALID_FORMAT, (short) 0, message);
    }

    static FieldValidationResult outOfRange(String message) {
        return new FieldValidationResult(FieldValidationStatus.OUT_OF_RANGE, (short) 0, message);
    }
}
