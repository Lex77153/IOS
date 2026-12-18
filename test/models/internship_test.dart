import 'package:flutter_test/flutter_test.dart';
import 'package:ios/models/internship.dart';

Map<String, dynamic> sampleJson({
  Object rating = 4.5,
  String format = 'online',
}) {
  return {
    'id': 1,
    'title': 'Стажёр',
    'company': 'Nomad Soft',
    'university': 'SDU',
    'city': 'Алматы',
    'format': format,
    'field': 'IT',
    'durationWeeks': 8,
    'rating': rating,
    'spots': 5,
    'description': 'Описание',
    'skills': ['Dart', 'Flutter'],
    'deadline': '2027-02-15',
  };
}

void main() {
  test('целый рейтинг превращается в double', () {
    final item = Internship.fromJson(sampleJson(rating: 5));
    expect(item.rating, isA<double>());
    expect(item.rating, 5.0);
  });

  test('toJson и fromJson сохраняют поля', () {
    final item = Internship.fromJson(sampleJson());
    final copy = Internship.fromJson(item.toJson());
    expect(copy.id, item.id);
    expect(copy.title, item.title);
    expect(copy.rating, item.rating);
    expect(copy.skills, item.skills);
    expect(copy.deadline, item.deadline);
  });

  test('formatLabel возвращает русское название', () {
    expect(
      Internship.fromJson(sampleJson(format: 'online')).formatLabel,
      'Онлайн',
    );
    expect(
      Internship.fromJson(sampleJson(format: 'offline')).formatLabel,
      'Офлайн',
    );
    expect(
      Internship.fromJson(sampleJson(format: 'hybrid')).formatLabel,
      'Гибрид',
    );
    expect(
      Internship.fromJson(sampleJson(format: 'other')).formatLabel,
      'other',
    );
  });
}
