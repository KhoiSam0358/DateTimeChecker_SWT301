import 'dart:convert';
import 'package:http/http.dart' as http;

/// Result returned from the server API.
class CheckDateResult {
  final bool valid;
  final String message;

  const CheckDateResult({required this.valid, required this.message});

  factory CheckDateResult.fromJson(Map<String, dynamic> json) {
    return CheckDateResult(
      valid: json['valid'] as bool,
      message: json['message'] as String,
    );
  }
}

/// Service to communicate with the DateTimeChecker Java server.
class ApiService {
  /// Base URL of the server. On Android emulator use 10.0.2.2 instead of localhost.
  /// For Windows desktop / web, localhost works fine.
  static String baseUrl = 'http://localhost:3000';

  /// Calls GET /api/check-date?day=&month=&year=
  static Future<CheckDateResult> checkDate({
    required int day,
    required int month,
    required int year,
  }) async {
    final uri = Uri.parse('$baseUrl/api/check-date').replace(
      queryParameters: {
        'day': day.toString(),
        'month': month.toString(),
        'year': year.toString(),
      },
    );

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return CheckDateResult.fromJson(json);
      } else {
        return CheckDateResult(
          valid: false,
          message: 'Server error: ${response.statusCode}',
        );
      }
    } catch (e) {
      return CheckDateResult(
        valid: false,
        message: 'Không thể kết nối server: $e',
      );
    }
  }
}
