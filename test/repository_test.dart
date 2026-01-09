import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nstyle_by_toney/features/scheduling/data/local_scheduling_repository.dart';
import 'package:nstyle_by_toney/features/scheduling/models/models.dart';

void main() {
  test('LocalSchedulingRepository round-trip save/load', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = LocalSchedulingRepository(prefs);

    final service = Service(
      id: 'svc_test',
      type: ServiceType.haircut,
      name: 'Test Service',
      durationMinutes: 25,
      priceCents: 2500,
      bufferMinutes: 0,
    );
    await repository.upsertService(service);
    final services = await repository.listServices();
    expect(services.any((s) => s.id == 'svc_test'), isTrue);

    final appointment = Appointment(
      id: 'apt_20250106_1100_TS_haircut',
      serviceId: 'svc_test',
      startUtc: DateTime(2025, 1, 6, 11).toUtc(),
      durationMinutes: 25,
      clientName: 'Test Stylist',
      status: AppointmentStatus.booked,
    );
    await repository.upsertAppointment(appointment);
    final dayAppointments =
        await repository.listAppointmentsForDay(DateTime(2025, 1, 6));
    expect(dayAppointments.any((a) => a.id == appointment.id), isTrue);

    final availability = Availability(
      weeklyRules: {
        1: DayAvailability(
          startMinutes: 8 * 60,
          endMinutes: 15 * 60,
          breaks: const [],
        ),
      },
      exceptions: const {},
    );
    await repository.saveAvailability(availability);
    final loaded = await repository.loadAvailability();
    expect(loaded.weeklyRules[1]?.startMinutes, 8 * 60);
  });
}
