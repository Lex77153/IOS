import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/internship.dart';

// Тип ошибки сети. Текст для пользователя выбирает экран
// на нужном языке (AppStrings.apiError), сервис языка не знает.
enum ApiError { noInternet, timeout, badData, server }

// Своя ошибка: тип и, для ошибки сервера, код ответа.
class ApiException implements Exception {
  final ApiError type;
  final int? statusCode;

  const ApiException(this.type, [this.statusCode]);

  @override
  String toString() => 'ApiException($type, $statusCode)';
}

class ApiService {
  // Адрес можно переопределить при запуске: --dart-define=API_URL=...
  static const String defaultUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://raw.githubusercontent.com/Lex77153/IOS/main/api/internships.json',
  );

  final http.Client _client;
  final String url;

  // Клиент можно подменить в тестах (MockClient).
  ApiService({http.Client? client, this.url = defaultUrl})
    : _client = client ?? http.Client();

  Future<List<Internship>> fetchInternships() async {
    try {
      // Таймаут, чтобы приложение не ждало ответа бесконечно.
      final response = await _client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw ApiException(ApiError.server, response.statusCode);
      }

      // utf8.decode нужен, чтобы русские буквы не превратились в "кракозябры".
      final data = jsonDecode(utf8.decode(response.bodyBytes)) as List;
      return data
          .map((item) => Internship.fromJson(item as Map<String, dynamic>))
          .toList();
    } on ApiException {
      // Наша ошибка уже с нужным типом — пробрасываем как есть.
      rethrow;
    } on SocketException {
      // Нет сети или не удалось найти сервер.
      throw const ApiException(ApiError.noInternet);
    } on http.ClientException {
      // Ошибка клиента http (например, обрыв соединения), для пользователя то же самое.
      throw const ApiException(ApiError.noInternet);
    } on TimeoutException {
      // Сервер не ответил за 10 секунд.
      throw const ApiException(ApiError.timeout);
    } on FormatException {
      // Тело ответа не является корректным JSON.
      throw const ApiException(ApiError.badData);
    } on TypeError {
      // JSON корректный, но структура не та (например, нет нужного поля).
      throw const ApiException(ApiError.badData);
    }
  }
}
