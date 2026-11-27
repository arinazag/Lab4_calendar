import 'package:flutter/material.dart';

import '../data/event_repository.dart';
import '../models/event.dart';
import '../state/calendar_state.dart';
import '../utils/date_utils.dart';
import 'event_form_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final CalendarState _state;

  @override
  void initState() {
    super.initState();
    _state = CalendarState(EventRepository());
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  Future<void> _openForm({Event? event}) async {
    final result = await Navigator.push<EventFormResult>(
      context,
      MaterialPageRoute(
        builder: (_) => EventFormScreen(
          initialEvent: event,
          initialDate: _state.selectedDate,
        ),
      ),
    );
    if (result == null) return;
    if (result.deleted && event != null) {
      _state.deleteEvent(event.id);
    } else if (result.event != null) {
      event == null
          ? _state.addEvent(result.event!)
          : _state.updateEvent(result.event!);
    }
  }

  Future<void> _confirmDelete(Event event) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить событие?'),
        content: Text(event.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok == true) _state.deleteEvent(event.id);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final month = _state.visibleMonth;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Предыдущий месяц',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _state.previousMonth,
                ),
                Flexible(
                  child: Text(
                    '${kMonthNames[month.month - 1]} ${month.year}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: 'Следующий месяц',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _state.nextMonth,
                ),
              ],
            ),
            centerTitle: true,
          ),
          body: Column(
            children: [
              const _WeekdayHeader(),
              GestureDetector(
                onHorizontalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v < -200) _state.nextMonth();
                  if (v > 200) _state.previousMonth();
                },
                child: _MonthGrid(state: _state),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatDate(_state.selectedDate),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              Expanded(child: _buildEventList()),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: 'Добавить событие',
            onPressed: () => _openForm(),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildEventList() {
    final events = _state.selectedDayEvents;
    if (events.isEmpty) {
      return const Center(child: Text('Нет событий на этот день'));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: events.length,
      itemBuilder: (context, i) {
        final e = events[i];
        return ListTile(
          leading: const Icon(Icons.event),
          title: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('${formatTime(e.start)} – ${formatTime(e.end)}'),
          onTap: () => _openForm(event: e),
          trailing: IconButton(
            tooltip: 'Удалить',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(e),
          ),
        );
      },
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          for (final d in kWeekdayShort)
            Expanded(
              child: Center(
                child: Text(
                  d,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.state});

  final CalendarState state;

  @override
  Widget build(BuildContext context) {
    final month = state.visibleMonth;
    final leading = DateTime(month.year, month.month, 1).weekday - 1;
    final total = daysInMonth(month.year, month.month);
    final cells = ((leading + total + 6) ~/ 7) * 7;
    final scheme = Theme.of(context).colorScheme;
    final today = DateTime.now();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.3,
      ),
      itemCount: cells,
      itemBuilder: (context, i) {
        final dayNum = i - leading + 1;
        if (dayNum < 1 || dayNum > total) return const SizedBox.shrink();

        final date = DateTime(month.year, month.month, dayNum);
        final selected = isSameDay(date, state.selectedDate);
        final isToday = isSameDay(date, today);

        return InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => state.selectDate(date),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: selected ? scheme.primary : null,
              borderRadius: BorderRadius.circular(8),
              border: isToday && !selected
                  ? Border.all(color: scheme.primary)
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$dayNum',
                  style: TextStyle(
                    color: selected ? scheme.onPrimary : null,
                    fontWeight: isToday ? FontWeight.bold : null,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: state.hasEvents(date)
                        ? (selected ? scheme.onPrimary : scheme.primary)
                        : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}