import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/app.dart';
import '../../scheduling/data/scheduling_repository.dart';
import '../../scheduling/models/models.dart';

class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  @override
  Widget build(BuildContext context) {
    final repository = AppRepository.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Availability')),
      body: FutureBuilder<Availability>(
        future: repository.loadAvailability(),
        builder: (context, snapshot) {
          final availability = snapshot.data;
          if (availability == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final sortedDays = availability.weeklyRules.keys.toList()..sort();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Weekly hours', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              ...sortedDays.map((day) {
                final rule = availability.weeklyRules[day]!;
                return Card(
                  child: ListTile(
                    title: Text(_weekdayLabel(day)),
                    subtitle: Text(_availabilityLabel(rule)),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _editDay(context, repository, availability, day, rule),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
              Text('Exceptions', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              if (availability.exceptions.isEmpty)
                const Text('No exceptions set yet.'),
              ...availability.exceptions.entries.map((entry) {
                return Card(
                  child: ListTile(
                    title: Text(entry.key),
                    subtitle: Text(_exceptionLabel(entry.value)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final updated = availability.copyWith(
                          exceptions: Map<String, DateException>.from(availability.exceptions)
                            ..remove(entry.key),
                        );
                        await repository.saveAvailability(updated);
                        if (!mounted) return;
                        setState(() {});
                      },
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _addException(context, repository, availability),
                icon: const Icon(Icons.add),
                label: const Text('Add exception'),
              ),
            ],
          );
        },
      ),
    );
  }

  String _weekdayLabel(int day) {
    final names = <int, String>{
      1: 'Monday',
      2: 'Tuesday',
      3: 'Wednesday',
      4: 'Thursday',
      5: 'Friday',
      6: 'Saturday',
      7: 'Sunday',
    };
    return names[day] ?? 'Day $day';
  }

  String _availabilityLabel(DayAvailability rule) {
    if (rule.endMinutes <= rule.startMinutes) {
      return 'Closed';
    }
    final start = _minutesToLabel(rule.startMinutes);
    final end = _minutesToLabel(rule.endMinutes);
    if (rule.breaks.isEmpty) {
      return '$start - $end';
    }
    final breakLabel = rule.breaks
        .map((b) => '${_minutesToLabel(b.startMinutes)}-${_minutesToLabel(b.endMinutes)}')
        .join(', ');
    return '$start - $end (Breaks: $breakLabel)';
  }

  String _exceptionLabel(DateException exception) {
    if (exception.closed) {
      return 'Closed';
    }
    final custom = exception.customHours;
    if (custom == null) {
      return 'Open';
    }
    return _availabilityLabel(custom);
  }

  String _minutesToLabel(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final time = DateTime(0, 1, 1, hour, minute);
    return DateFormat('h:mm a').format(time);
  }

  Future<void> _editDay(
    BuildContext context,
    SchedulingRepository repository,
    Availability availability,
    int day,
    DayAvailability rule,
  ) async {
    var start = rule.startMinutes;
    var end = rule.endMinutes;
    var breakStart = rule.breaks.isNotEmpty ? rule.breaks.first.startMinutes : 13 * 60;
    var breakEnd = rule.breaks.isNotEmpty ? rule.breaks.first.endMinutes : 14 * 60;
    var includeBreak = rule.breaks.isNotEmpty;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit ${_weekdayLabel(day)}'),
          content: StatefulBuilder(
            builder: (context, setModalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Start: ${_minutesToLabel(start)}')),
                      TextButton(
                        onPressed: () async {
                          final time = await _pickTime(context, start);
                          if (time == null) return;
                          setModalState(() => start = time);
                        },
                        child: const Text('Pick'),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: Text('End: ${_minutesToLabel(end)}')),
                      TextButton(
                        onPressed: () async {
                          final time = await _pickTime(context, end);
                          if (time == null) return;
                          setModalState(() => end = time);
                        },
                        child: const Text('Pick'),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    value: includeBreak,
                    onChanged: (value) => setModalState(() => includeBreak = value),
                    title: const Text('Include break'),
                  ),
                  if (includeBreak)
                    Row(
                      children: [
                        Expanded(child: Text('Break start: ${_minutesToLabel(breakStart)}')),
                        TextButton(
                          onPressed: () async {
                            final time = await _pickTime(context, breakStart);
                            if (time == null) return;
                            setModalState(() => breakStart = time);
                          },
                          child: const Text('Pick'),
                        ),
                      ],
                    ),
                  if (includeBreak)
                    Row(
                      children: [
                        Expanded(child: Text('Break end: ${_minutesToLabel(breakEnd)}')),
                        TextButton(
                          onPressed: () async {
                            final time = await _pickTime(context, breakEnd);
                            if (time == null) return;
                            setModalState(() => breakEnd = time);
                          },
                          child: const Text('Pick'),
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result != true) {
      return;
    }

    final breaks = includeBreak
        ? [TimeRange(startMinutes: breakStart, endMinutes: breakEnd)]
        : <TimeRange>[];
    final updatedRule = DayAvailability(
      startMinutes: start,
      endMinutes: end,
      breaks: breaks,
    );
    final updatedRules = Map<int, DayAvailability>.from(availability.weeklyRules)
      ..[day] = updatedRule;
    await repository.saveAvailability(
      availability.copyWith(weeklyRules: updatedRules),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _addException(
    BuildContext context,
    SchedulingRepository repository,
    Availability availability,
  ) async {
    final pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: DateTime.now(),
    );
    if (!context.mounted) return;
    if (pickedDate == null) return;

    var closed = true;
    var start = 10 * 60;
    var end = 16 * 60;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Exception details'),
          content: StatefulBuilder(
            builder: (context, setModalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    value: closed,
                    onChanged: (value) => setModalState(() => closed = value),
                    title: const Text('Closed'),
                  ),
                  if (!closed)
                    Row(
                      children: [
                        Expanded(child: Text('Start: ${_minutesToLabel(start)}')),
                        TextButton(
                          onPressed: () async {
                            final time = await _pickTime(context, start);
                            if (time == null) return;
                            setModalState(() => start = time);
                          },
                          child: const Text('Pick'),
                        ),
                      ],
                    ),
                  if (!closed)
                    Row(
                      children: [
                        Expanded(child: Text('End: ${_minutesToLabel(end)}')),
                        TextButton(
                          onPressed: () async {
                            final time = await _pickTime(context, end);
                            if (time == null) return;
                            setModalState(() => end = time);
                          },
                          child: const Text('Pick'),
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result != true) return;

    final key = DateFormat('yyyy-MM-dd').format(pickedDate);
    final exception = closed
        ? const DateException(closed: true)
        : DateException(
            closed: false,
            customHours: DayAvailability(
              startMinutes: start,
              endMinutes: end,
              breaks: const [],
            ),
          );
    final updatedExceptions = Map<String, DateException>.from(availability.exceptions)
      ..[key] = exception;
    await repository.saveAvailability(
      availability.copyWith(exceptions: updatedExceptions),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<int?> _pickTime(BuildContext context, int minutes) async {
    final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    final picked = await showTimePicker(context: context, initialTime: time);
    if (picked == null) return null;
    return picked.hour * 60 + picked.minute;
  }
}
