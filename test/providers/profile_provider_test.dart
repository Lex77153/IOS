import 'package:flutter_test/flutter_test.dart';
import 'package:ios/models/internship.dart';
import 'package:ios/models/student_profile.dart';
import 'package:ios/providers/profile_provider.dart';
import 'package:ios/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Internship dartJob = Internship(
  id: 1,
  title: 'Flutter',
  company: 'Nomad Soft',
  university: 'SDU',
  city: 'Алматы',
  format: 'online',
  field: 'IT',
  description: 'Описание',
  deadline: '2027-02-15',
  durationWeeks: 8,
  spots: 5,
  rating: 4.5,
  skills: ['Dart', 'Git'],
);

const Internship designJob = Internship(
  id: 2,
  title: 'Дизайн',
  company: 'Studio',
  university: 'КБТУ',
  city: 'Астана',
  format: 'offline',
  field: 'Дизайн',
  description: 'Описание',
  deadline: '2027-02-15',
  durationWeeks: 6,
  spots: 3,
  rating: 4.0,
  skills: ['Figma'],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('addSkill добавляет навык, removeSkill удаляет', () async {
    final provider = ProfileProvider(await StorageService.create(), 'daniel');
    expect(provider.profile.skills, isEmpty);

    expect(provider.addSkill('  Flutter '), true);
    expect(provider.profile.skills, ['Flutter']);

    provider.removeSkill('Flutter');
    expect(provider.profile.skills, isEmpty);
  });

  test('дубликат и пустой навык игнорируются', () async {
    final provider = ProfileProvider(await StorageService.create(), 'daniel');
    provider.addSkill('Flutter');

    expect(provider.addSkill('flutter'), false);
    expect(provider.addSkill('   '), false);
    expect(provider.profile.skills, ['Flutter']);
  });

  test('updateInfo меняет поля и уведомляет слушателей', () async {
    final provider = ProfileProvider(await StorageService.create(), 'daniel');
    var notified = 0;
    provider.addListener(() => notified++);

    provider.updateInfo(name: 'Айдар', university: 'SDU', course: '3 курс');
    expect(provider.profile.name, 'Айдар');
    expect(provider.profile.university, 'SDU');
    expect(provider.profile.course, '3 курс');
    expect(notified, 1);
  });

  test('профиль сохраняется после перезапуска', () async {
    final first = ProfileProvider(await StorageService.create(), 'daniel');
    first.updateInfo(name: 'Айдар', email: 'a@sdu.edu.kz');
    first.addSkill('Dart');
    // Даём записи на диск завершиться.
    await Future<void>.delayed(Duration.zero);

    // «Перезапуск»: новый StorageService и новый провайдер.
    final second = ProfileProvider(await StorageService.create(), 'daniel');
    expect(second.profile.name, 'Айдар');
    expect(second.profile.email, 'a@sdu.edu.kz');
    expect(second.profile.skills, ['Dart']);
  });

  test('matchingInternships подбирает по навыкам без учёта регистра', () async {
    final provider = ProfileProvider(await StorageService.create(), 'daniel');
    expect(provider.matchingInternships([dartJob, designJob]), isEmpty);

    provider.addSkill('dart');
    final result = provider.matchingInternships([dartJob, designJob]);
    expect(result.map((e) => e.id), [1]);
  });

  test(
    'профиль по умолчанию, затем сохранённый, у каждого аккаунта свой',
    () async {
      final storage = await StorageService.create();
      const start = StudentProfile(name: 'Даниэл', skills: ['Flutter']);

      // Пока ничего не сохраняли — профиль аккаунта по умолчанию.
      final first = ProfileProvider(storage, 'daniel', initial: start);
      expect(first.profile.name, 'Даниэл');
      first.addSkill('Git');
      await Future<void>.delayed(Duration.zero);

      // После сохранения читается уже сохранённый профиль.
      final again = ProfileProvider(storage, 'daniel', initial: start);
      expect(again.profile.skills, ['Flutter', 'Git']);

      // У другого аккаунта профиль свой.
      expect(ProfileProvider(storage, 'almazbek').profile.skills, isEmpty);
    },
  );
}
