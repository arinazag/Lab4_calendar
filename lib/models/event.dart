/// Модель события календаря.
class Event {
  final String id;
  final String title;
  final DateTime start;
  final DateTime end;

  const Event({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
  });

  Event copyWith({String? title, DateTime? start, DateTime? end}) => Event(
        id: id,
        title: title ?? this.title,
        start: start ?? this.start,
        end: end ?? this.end,
      );
}