// Профиль студента: хранится на устройстве, на сервер не отправляется.
class StudentProfile {
  final String name;
  final String university;
  final String course; // например, "3 курс"
  final String about;
  final String email;
  final String telegram;
  final List<String> skills;

  const StudentProfile({
    this.name = '',
    this.university = '',
    this.course = '',
    this.about = '',
    this.email = '',
    this.telegram = '',
    this.skills = const [],
  });

  // Пустой профиль: так выглядит приложение до заполнения.
  const StudentProfile.empty() : this();

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      name: json['name'] as String? ?? '',
      university: json['university'] as String? ?? '',
      course: json['course'] as String? ?? '',
      about: json['about'] as String? ?? '',
      email: json['email'] as String? ?? '',
      telegram: json['telegram'] as String? ?? '',
      skills: List<String>.from(json['skills'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'university': university,
    'course': course,
    'about': about,
    'email': email,
    'telegram': telegram,
    'skills': skills,
  };

  // Копия с изменёнными полями: сам объект неизменяемый.
  StudentProfile copyWith({
    String? name,
    String? university,
    String? course,
    String? about,
    String? email,
    String? telegram,
    List<String>? skills,
  }) {
    return StudentProfile(
      name: name ?? this.name,
      university: university ?? this.university,
      course: course ?? this.course,
      about: about ?? this.about,
      email: email ?? this.email,
      telegram: telegram ?? this.telegram,
      skills: skills ?? this.skills,
    );
  }

  bool get isEmpty => name.isEmpty;

  // Первые буквы до двух слов имени для аватара: "Айдар Нурлан" -> "АН".
  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return '?';
    return words.take(2).map((w) => w[0]).join().toUpperCase();
  }
}
