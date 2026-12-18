import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ios/services/api_service.dart';

const String body = '''
[
  {"id": 1, "title": "Стажёр", "company": "Nomad Soft", "university": "SDU",
   "city": "Алматы", "format": "online", "field": "IT", "durationWeeks": 8,
   "rating": 5, "spots": 5, "description": "Описание", "skills": ["Dart"],
   "deadline": "2027-02-15"}
]
''';

void main() {
  test('код 200: список разбирается', () async {
    final client = MockClient(
      (request) async => http.Response.bytes(utf8.encode(body), 200),
    );
    final list = await ApiService(client: client).fetchInternships();
    expect(list.length, 1);
    expect(list.first.title, 'Стажёр');
    expect(list.first.rating, 5.0);
  });

  test('код 500: ApiException с кодом', () async {
    final client = MockClient((request) async => http.Response('', 500));
    expect(
      ApiService(client: client).fetchInternships(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Ошибка сервера: код 500',
        ),
      ),
    );
  });

  test('SocketException: нет интернета', () async {
    final client = MockClient(
      (request) async => throw const SocketException('x'),
    );
    expect(
      ApiService(client: client).fetchInternships(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Нет подключения к интернету',
        ),
      ),
    );
  });

  test('неверный JSON: ApiException', () async {
    final client = MockClient(
      (request) async => http.Response('not json', 200),
    );
    expect(
      ApiService(client: client).fetchInternships(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Неверный формат данных',
        ),
      ),
    );
  });
}
