import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/rental_prediction.dart';

/// User-facing Arabic exception returned when the FastAPI backend
/// is unreachable, times out, or rejects invalid input.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);
  @override
  String toString() => message;
}

/// Communicates with the deployed FastAPI backend on Render for:
/// 1) Rental price prediction (`POST /predict`)
/// 2) AI-generated Arabic property description (`POST /describe`)
class RentalApiService {
  static const String _baseUrl = 'https://rental-price-api-4phj.onrender.com';

  // Render free instances may sleep when idle; first request can take up to 60s.
  static const Duration _timeout = Duration(seconds: 60);

  final http.Client _client;
  RentalApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Predicts monthly rent (price, low, high) in DZD based on property specs.
  Future<PredictionResult> predict(PropertyInput input) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$_baseUrl/predict'),
            headers: const {
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(input.toJson()),
          )
          .timeout(_timeout);

      final body = utf8.decode(response.bodyBytes);

      switch (response.statusCode) {
        case 200:
          return PredictionResult.fromJson(
            jsonDecode(body) as Map<String, dynamic>,
          );
        case 422:
          throw ApiException(_parseValidationError(body));
        default:
          if (response.statusCode >= 500) {
            throw const ApiException(
              'تعذر الاتصال بخادم التنبؤ مؤقتاً. يرجى المحاولة بعد لحظات.',
            );
          }
          throw ApiException('خطأ غير متوقع (${response.statusCode}).');
      }
    } on TimeoutException {
      throw const ApiException(
        'استغرق الخادم وقتاً أطول من المعتاد للاستيقاظ. يرجى المحاولة مرة أخرى.',
      );
    } on SocketException {
      throw const ApiException(
        'لا يوجد اتصال بالإنترنت. تحقق من الشبكة وحاول مرة أخرى.',
      );
    } on http.ClientException {
      throw const ApiException('تعذر الوصول إلى خادم التنبؤ.');
    } on FormatException {
      throw const ApiException('استجابة غير صالحة من الخادم.');
    }
  }

  /// Requests an AI-generated marketing description from `POST /describe`.
  Future<String> generateDescription(PropertyInput input, {double? price}) async {
    try {
      final payload = <String, dynamic>{
        ...input.toJson(),
        if (price != null && price > 0) 'price': price,
      };
      final response = await _client
          .post(
            Uri.parse('$_baseUrl/describe'),
            headers: const {
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(_timeout);

      final body = utf8.decode(response.bodyBytes);

      switch (response.statusCode) {
        case 200:
          final data = jsonDecode(body) as Map<String, dynamic>;
          final text = (data['description'] as String?)?.trim() ?? '';
          if (text.isEmpty) {
            throw const ApiException('لم يرجع الخادم نصاً وصفياً.');
          }
          return text;
        case 422:
          throw ApiException(_parseValidationError(body));
        default:
          throw ApiException('تعذر توليد الوصف من الخادم (${response.statusCode}).');
      }
    } on TimeoutException {
      throw const ApiException('انتهت مهلة الاتصال بخدمة الوصف الذكي.');
    } on SocketException {
      throw const ApiException('لا يوجد اتصال بالإنترنت.');
    } on http.ClientException {
      throw const ApiException('تعذر الوصول إلى خدمة الوصف الذكي.');
    } on FormatException {
      throw const ApiException('استجابة غير صالحة من الخادم.');
    }
  }

  String _parseValidationError(String body) {
    try {
      final data = jsonDecode(body) as Map<String, dynamic>;
      final detail = data['detail'];
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first as Map<String, dynamic>;
        final msg = first['msg']?.toString();
        if (msg != null && msg.isNotEmpty) {
          return 'بيانات غير صالحة: $msg';
        }
      }
      if (detail is String && detail.isNotEmpty) return detail;
    } catch (_) {}
    return 'يرجى التحقق من القيم المدخلة.';
  }
}
