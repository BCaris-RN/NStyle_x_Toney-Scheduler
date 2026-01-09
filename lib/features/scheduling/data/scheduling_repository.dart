import '../models/models.dart';

abstract class SchedulingRepository {
  Future<List<Appointment>> listAppointmentsForDay(DateTime dayLocal);
  Future<void> upsertAppointment(Appointment appointment);
  Future<void> cancelAppointment(String id);
  Future<List<Service>> listServices();
  Future<void> upsertService(Service service);
  Future<Availability> loadAvailability();
  Future<void> saveAvailability(Availability availability);
}
