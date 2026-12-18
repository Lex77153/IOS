// Модель стажировки: данные приходят с сервера в виде JSON.
class Internship {
  final int id;
  final String title;
  final String company;
  final String university;
  final String city;
  final String format;
  final String field;
  final String description;
  final String deadline;
  final int durationWeeks;
  final int spots;
  final double rating;
  final List<String> skills;

  const Internship({
    required this.id,
    required this.title,
    required this.company,
    required this.university,
    required this.city,
    required this.format,
    required this.field,
    required this.description,
    required this.deadline,
    required this.durationWeeks,
    required this.spots,
    required this.rating,
    required this.skills,
  });

  factory Internship.fromJson(Map<String, dynamic> json) {
    return Internship(
      id: json['id'] as int,
      title: json['title'] as String,
      company: json['company'] as String,
      university: json['university'] as String,
      city: json['city'] as String,
      format: json['format'] as String,
      field: json['field'] as String,
      description: json['description'] as String,
      deadline: json['deadline'] as String,
      durationWeeks: json['durationWeeks'] as int,
      spots: json['spots'] as int,
      // Сервер может прислать рейтинг целым числом (5), а не 5.0.
      // Приведение "as double" в этом случае упало бы с ошибкой,
      // поэтому читаем как num и преобразуем в double.
      rating: (json['rating'] as num).toDouble(),
      skills: List<String>.from(json['skills'] as List),
    );
  }

  // Нужен, чтобы сохранять избранное на диск в виде JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'company': company,
      'university': university,
      'city': city,
      'format': format,
      'field': field,
      'description': description,
      'deadline': deadline,
      'durationWeeks': durationWeeks,
      'spots': spots,
      'rating': rating,
      'skills': skills,
    };
  }

  // Человекочитаемое название формата для интерфейса.
  String get formatLabel {
    switch (format) {
      case 'online':
        return 'Онлайн';
      case 'offline':
        return 'Офлайн';
      case 'hybrid':
        return 'Гибрид';
      default:
        return format;
    }
  }
}
