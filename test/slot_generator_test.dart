import 'package:flutter_test/flutter_test.dart';

import 'package:nstyle_by_toney/features/scheduling/models/models.dart';
import 'package:nstyle_by_toney/features/scheduling/utils/slot_generator.dart';

void main() {
  test('generateAvailableSlots returns expected slots for a day', () {
    final availability = Availability(
      weeklyRules: {
        1: DayAvailability(
          startMinutes: 9 * 60,
          endMinutes: 12 * 60,
          breaks: const [TimeRange(startMinutes: 10 * 60 + 30, endMinutes: 10 * 60 + 45)],
        ),
      },
      exceptions: const {},
    );

    final service = Service(
      id: 'svc_haircut',
      type: ServiceType.haircut,
      name: 'Haircut',
      durationMinutes: 30,
      priceCents: 3000,
      bufferMinutes: 0,
    );

    final day = DateTime(2025, 1, 6);
    final appointment = Appointment(
      id: 'apt_20250106_0930_AS_haircut',
      serviceId: 'svc_haircut',
      startUtc: DateTime(2025, 1, 6, 9, 30).toUtc(),
      durationMinutes: 30,
      clientName: 'Ava Stone',
      status: AppointmentStatus.booked,
    );

    final slots = generateAvailableSlots(
      dayLocal: day,
      service: service,
      availability: availability,
      appointments: [appointment],
    );

    final labels = slots.map((slot) => '${slot.hour}:${slot.minute.toString().padLeft(2, '0')}').toList();
    expect(labels, [
      '9:00',
      '10:00',
      '10:45',
      '11:00',
      '11:15',
      '11:30',
    ]);
  });
}
