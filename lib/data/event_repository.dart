import '../models/event.dart';
import '../utils/date_utils.dart';

class EventRepository {
  final List<Event> _events = [];

  List<Event> eventsForDay(DateTime day) {
    final result = _events.where((e) => isSameDay(e.start, day)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return result;
  }

  bool hasEvents(DateTime day) => _events.any((e) => isSameDay(e.start, day));

  void add(Event event) => _events.add(event);

  void update(Event event) {
    final i = _events.indexWhere((e) => e.id == event.id);
    if (i != -1) _events[i] = event;
  }

  void delete(String id) => _events.removeWhere((e) => e.id == id);
}