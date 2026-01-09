import '../models/models.dart';

class DailyInsights {
  const DailyInsights({
    required this.totalMinutes,
    required this.totalRevenueCents,
    required this.byServiceType,
  });

  final int totalMinutes;
  final int totalRevenueCents;
  final Map<ServiceType, int> byServiceType;
}

DailyInsights buildDailyInsights({
  required List<Appointment> appointments,
  required List<Service> services,
}) {
  final serviceMap = {for (final s in services) s.id: s};
  final totals = <ServiceType, int>{
    for (final type in ServiceType.values) type: 0,
  };
  var totalMinutes = 0;
  var totalRevenue = 0;

  for (final appointment in appointments) {
    if (appointment.status != AppointmentStatus.booked) {
      continue;
    }
    final service = serviceMap[appointment.serviceId];
    if (service == null) {
      continue;
    }
    totals[service.type] = (totals[service.type] ?? 0) + service.priceCents;
    totalRevenue += service.priceCents;
    totalMinutes += appointment.durationMinutes;
  }

  return DailyInsights(
    totalMinutes: totalMinutes,
    totalRevenueCents: totalRevenue,
    byServiceType: totals,
  );
}
