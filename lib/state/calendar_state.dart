import 'package:flutter/foundation.dart';

import '../data/event_repository.dart';
import '../models/event.dart';
import '../utils/date_utils.dart';

class CalendarState extends ChangeNotifier {
  CalendarState(this._repository) {
    final now = DateTime.now();
    _selectedDate = dateOnly(now);
    _visibleMonth = DateTime(now.year, now.month);
  }

  final EventRepository _repository;
  late DateTime _selectedDate;
  late DateTime _visibleMonth;

  DateTime get selectedDate => _selectedDate;
  DateTime get visibleMonth => _visibleMonth;
  List<Event> get selectedDayEvents => _repository.eventsForDay(_selectedDate);

  bool hasEvents(DateTime day) => _repository.hasEvents(day);

  void selectDate(DateTime date) {
    _selectedDate = dateOnly(date);
    notifyListeners();
  }

  void previousMonth() => _moveMonth(-1);
  void nextMonth() => _moveMonth(1);

  void _moveMonth(int delta) {
    _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);

    final day = _selectedDate.day.clamp(
      1,
      daysInMonth(_visibleMonth.year, _visibleMonth.month),
    );
    _selectedDate = DateTime(_visibleMonth.year, _visibleMonth.month, day);
    notifyListeners();
  }

  void addEvent(Event event) {
    _repository.add(event);
    _showDateOf(event);
  }

  void updateEvent(Event event) {
    _repository.update(event);
    _showDateOf(event);
  }

  void deleteEvent(String id) {
    _repository.delete(id);
    notifyListeners();
  }

  void _showDateOf(Event event) {
    _selectedDate = dateOnly(event.start);
    _visibleMonth = DateTime(event.start.year, event.start.month);
    notifyListeners();
  }
}