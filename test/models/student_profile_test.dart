import 'package:flutter_test/flutter_test.dart';
import 'package:ios/models/student_profile.dart';

void main() {
  test('toJson и fromJson возвращают тот же профиль', () {
    const profile = StudentProfile(
      name: 'Айдар Нурлан',
      university: 'SDU',
      course: '3 курс',
      about: 'Люблю Flutter',
      email: 'a@sdu.edu.kz',
      telegram: '@aidar',
      skills: ['Dart', 'Git'],
    );

    final copy = StudentProfile.fromJson(profile.toJson());
    expect(copy.name, 'Айдар Нурлан');
    expect(copy.university, 'SDU');
    expect(copy.course, '3 курс');
    expect(copy.about, 'Люблю Flutter');
    expect(copy.email, 'a@sdu.edu.kz');
    expect(copy.telegram, '@aidar');
    expect(copy.skills, ['Dart', 'Git']);
  });

  test('fromJson не падает на пустых данных', () {
    final profile = StudentProfile.fromJson({});
    expect(profile.isEmpty, true);
    expect(profile.skills, isEmpty);
  });

  test('пустой профиль и инициалы', () {
    const empty = StudentProfile.empty();
    expect(empty.isEmpty, true);
    expect(empty.initials, '?');

    expect(const StudentProfile(name: 'айдар нурлан').initials, 'АН');
    expect(const StudentProfile(name: 'Айдар').initials, 'А');
    expect(const StudentProfile(name: 'Али Ахмет Оглы').initials, 'АА');
  });

  test('copyWith меняет только указанные поля', () {
    const profile = StudentProfile(name: 'Айдар', course: '2 курс');
    final updated = profile.copyWith(course: '3 курс');
    expect(updated.name, 'Айдар');
    expect(updated.course, '3 курс');
  });
}
