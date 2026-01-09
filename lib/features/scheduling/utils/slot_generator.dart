import '../models/models.dart';

List<DateTime> generateAvailableSlots({
  required DateTime dayLocal,
  required Service service,
  required Availability availability,
  required List<Appointment> appointments,
}) {
  final date = DateTime(dayLocal.year, dayLocal.month, dayLocal.day);
  final exceptionKey = _dateKey(date);
  final exception = availability.exceptions[exceptionKey];
  if (exception?.closed == true) {
    return [];
  }

  DayAvailability? dayAvailability = availability.weeklyRules[date.weekday];
  if (exception?.customHours != null) {
    dayAvailability = exception!.customHours;
  }
  if (dayAvailability == null || dayAvailability.endMinutes <= dayAvailability.startMinutes) {
    return [];
  }

  final bookedRanges = <TimeRange>[];
  for (final appointment in appointments) {
    if (appointment.status != AppointmentStatus.booked) {
      continue;
    }
    final localStart = appointment.startUtc.toLocal();
    if (localStart.year == date.year &&
        localStart.month == date.month &&
        localStart.day == date.day) {
      final startMinutes = localStart.hour * 60 + localStart.minute;
      bookedRanges.add(TimeRange(
        startMinutes: startMinutes,
        endMinutes: startMinutes + appointment.durationMinutes,
      ));
    }
  }

  final duration = service.durationMinutes + service.bufferMinutes;
  final slots = <DateTime>[];
  final slotStart = dayAvailability.startMinutes;
  final slotEnd = dayAvailability.endMinutes;

  for (var minute = slotStart; minute + duration <= slotEnd; minute += 15) {
    final candidate = TimeRange(
      startMinutes: minute,
      endMinutes: minute + duration,
    );
    if (_overlapsBreak(candidate, dayAvailability.breaks)) {
      continue;
    }
    if (_overlapsBooked(candidate, bookedRanges)) {
      continue;
    }
    slots.add(date.add(Duration(minutes: minute)));
  }

  slots.sort();
  return slots;
}

String _dateKey(DateTime date) {
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

bool _overlapsBreak(TimeRange candidate, List<TimeRange> breaks) {
  for (final pause in breaks) {
    if (_overlap(candidate, pause)) {
      return true;
    }
  }
  return false;
}

bool _overlapsBooked(TimeRange candidate, List<TimeRange> booked) {
  for (final appointment in booked) {
    if (_overlap(candidate, appointment)) {
      return true;
    }
  }
  return false;
}

bool _overlap(TimeRange a, TimeRange b) {
  return a.startMinutes < b.endMinutes && b.startMinutes < a.endMinutes;
}
