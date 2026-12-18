import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ios/providers/internship_provider.dart';
import 'package:ios/services/api_service.dart';

String makeItem(int id, String title, String university, String format) {
  return jsonEncode({
    'id': id,
    'title': title,
    'company': 'Nomad Soft',
    'university': university,
    'city': 'Алматы',
    'format': format,
    'field': 'IT',
    'durationWeeks': 8,
    'rating': 4.5,
    'spots': 5,
    'description': 'Описание',
    'skills': ['Dart'],
    'deadline': '2027-02-15',
  });
}

InternshipProvider okProvider() {
  final body = '[${makeItem(1, 'Flutter', 'SDU', 'online')},'
      '${makeItem(2, 'Дизайн', 'КБТУ', 'offline')},'
      '${makeItem(3, 'Аналитика', 'SDU', 'hybrid')}]';
  final client = MockClient(
      (request) async => http.Response.bytes(utf8.encode(body), 200));
  return InternshipProvider(ApiService(client: client));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('load: успех', () async {
    final provider = okProvider();
    expect(provider.status, LoadStatus.loading);
    await provider.load();
    expect(provider.status, LoadStatus.success);
    expect(provider.visibleInternships.length, 3);
  });

  test('load: ошибка сети', () async {
    final client = MockClient((request) async => throw const SocketException('x'));
    final provider = InternshipProvider(ApiService(client: client));
    await provider.load();
    expect(provider.status, LoadStatus.error);
    expect(provider.errorMessage, 'Нет подключения к интернету');
  });

  test('setFormat фильтрует список', () async {
    final provider = okProvider();
    await provider.load();
    provider.setFormat('online');
    expect(provider.visibleInternships.length, 1);
    provider.setFormat(null);
    expect(provider.visibleInternships.length, 3);
  });

  test('setQuery фильтрует после задержки', () async {
    final provider = okProvider();
    await provider.load();
    provider.setQuery('дизайн');
    // Сразу после ввода фильтр ещё не применён (debounce).
    expect(provider.visibleInternships.length, 3);
    await Future.delayed(const Duration(milliseconds: 500));
    expect(provider.visibleInternships.length, 1);
    expect(provider.visibleInternships.first.title, 'Дизайн');
  });

  test('universities без повторов и по алфавиту', () async {
    final provider = okProvider();
    await provider.load();
    expect(provider.universities, ['SDU', 'КБТУ']);
    expect(provider.countForUniversity('SDU'), 2);
  });
}
