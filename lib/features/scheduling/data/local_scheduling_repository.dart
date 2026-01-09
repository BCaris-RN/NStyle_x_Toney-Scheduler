import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'scheduling_repository.dart';

class LocalSchedulingRepository implements SchedulingRepository {
  LocalSchedulingRepository(this._prefs);

  static const _servicesKey = 'services_json';
  static const _appointmentsKey = 'appointments_json';
  static const _availabilityKey = 'availability_json';

  final SharedPreferences _prefs;

  Future<void> ensureSeedData() async {
    if (!_prefs.containsKey(_servicesKey)) {
      final services = _defaultServices();
      await _prefs.setString(_servicesKey, jsonEncode(
        services.map((s) => s.toJson()).toList(),
      ));
    }
    if (!_prefs.containsKey(_appointmentsKey)) {
      final appointments = _seedAppointments();
      await _prefs.setString(_appointmentsKey, jsonEncode(
        appointments.map((a) => a.toJson()).toList(),
      ));
    }
    if (!_prefs.containsKey(_availabilityKey)) {
      await _prefs.setString(
        _availabilityKey,
        jsonEncode(_defaultAvailability().toJson()),
      );
    }
  }

  @override
  Future<List<Appointment>> listAppointmentsForDay(DateTime dayLocal) async {
    final appointments = await _loadAppointments();
    final dayStart = DateTime(dayLocal.year, dayLocal.month, dayLocal.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final filtered = appointments.where((appointment) {
      final localStart = appointment.startUtc.toLocal();
      return localStart.isAfter(dayStart.subtract(const Duration(seconds: 1))) &&
          localStart.isBefore(dayEnd);
    }).toList();
    filtered.sort((a, b) => a.startUtc.compareTo(b.startUtc));
    return filtered;
  }

  @override
  Future<void> upsertAppointment(Appointment appointment) async {
    final appointments = await _loadAppointments();
    final index = appointments.indexWhere((a) => a.id == appointment.id);
    if (index >= 0) {
      appointments[index] = appointment;
    } else {
      appointments.add(appointment);
    }
    appointments.sort((a, b) => a.startUtc.compareTo(b.startUtc));
    await _saveAppointments(appointments);
  }

  @override
  Future<void> cancelAppointment(String id) async {
    final appointments = await _loadAppointments();
    final index = appointments.indexWhere((a) => a.id == id);
    if (index >= 0) {
      appointments[index] = appointments[index]
          .copyWith(status: AppointmentStatus.cancelled);
      await _saveAppointments(appointments);
    }
  }

  @override
  Future<List<Service>> listServices() async {
    final services = await _loadServices();
    services.sort((a, b) => a.name.compareTo(b.name));
    return services;
  }

  @override
  Future<void> upsertService(Service service) async {
    final services = await _loadServices();
    final index = services.indexWhere((s) => s.id == service.id);
    if (index >= 0) {
      services[index] = service;
    } else {
      services.add(service);
    }
    services.sort((a, b) => a.name.compareTo(b.name));
    await _prefs.setString(
      _servicesKey,
      jsonEncode(services.map((s) => s.toJson()).toList()),
    );
  }

  @override
  Future<Availability> loadAvailability() async {
    final raw = _prefs.getString(_availabilityKey);
    if (raw == null) {
      final availability = _defaultAvailability();
      await saveAvailability(availability);
      return availability;
    }
    return Availability.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  }

  @override
  Future<void> saveAvailability(Availability availability) async {
    await _prefs.setString(
      _availabilityKey,
      jsonEncode(availability.toJson()),
    );
  }

  Future<List<Service>> _loadServices() async {
    final raw = _prefs.getString(_servicesKey);
    if (raw == null) {
      return List<Service>.from(_defaultServices());
    }
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((e) => Service.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<Appointment>> _loadAppointments() async {
    final raw = _prefs.getString(_appointmentsKey);
    if (raw == null) {
      return _seedAppointments();
    }
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((e) => Appointment.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _saveAppointments(List<Appointment> appointments) async {
    await _prefs.setString(
      _appointmentsKey,
      jsonEncode(appointments.map((a) => a.toJson()).toList()),
    );
  }

  List<Service> _defaultServices() {
    return [
      const Service(
        id: 'svc_haircut',
        type: ServiceType.haircut,
        name: 'Signature Haircut',
        durationMinutes: 30,
        priceCents: 3500,
        bufferMinutes: 0,
      ),
      const Service(
        id: 'svc_haircut_wash',
        type: ServiceType.haircutWash,
        name: 'Haircut + Wash',
        durationMinutes: 45,
        priceCents: 5000,
        bufferMinutes: 0,
      ),
      const Service(
        id: 'svc_perm',
        type: ServiceType.perm,
        name: 'Soft Perm',
        durationMinutes: 90,
        priceCents: 12000,
        bufferMinutes: 0,
      ),
      const Service(
        id: 'svc_color',
        type: ServiceType.color,
        name: 'Custom Color',
        durationMinutes: 120,
        priceCents: 15000,
        bufferMinutes: 15,
      ),
    ];
  }

  Availability _defaultAvailability() {
    final standard = DayAvailability(
      startMinutes: 9 * 60,
      endMinutes: 18 * 60,
      breaks: const [TimeRange(startMinutes: 13 * 60, endMinutes: 14 * 60)],
    );
    final weeklyRules = <int, DayAvailability>{
      for (var day = 1; day <= 5; day++) day: standard,
      6: standard.copyWith(startMinutes: 10 * 60, endMinutes: 16 * 60),
      7: DayAvailability(startMinutes: 0, endMinutes: 0, breaks: const []),
    };
    return Availability(weeklyRules: weeklyRules, exceptions: const {});
  }

  List<Appointment> _seedAppointments() {
    final now = DateTime.now();
    final baseDay = DateTime(now.year, now.month, now.day);
    return [
      Appointment(
        id: _appointmentId(baseDay, 10, 0, 'AS', ServiceType.haircut),
        serviceId: 'svc_haircut',
        startUtc: baseDay.add(const Duration(hours: 10)).toUtc(),
        durationMinutes: 30,
        clientName: 'Ava Stone',
        clientPhone: '555-0121',
        notes: 'Layer refresh',
        status: AppointmentStatus.booked,
      ),
      Appointment(
        id: _appointmentId(baseDay, 14, 30, 'JM', ServiceType.color),
        serviceId: 'svc_color',
        startUtc: baseDay.add(const Duration(hours: 14, minutes: 30)).toUtc(),
        durationMinutes: 120,
        clientName: 'Jordan Miles',
        clientPhone: '555-0188',
        notes: 'Warm caramel tones',
        status: AppointmentStatus.booked,
      ),
      Appointment(
        id: _appointmentId(baseDay.add(const Duration(days: 1)), 11, 0, 'ER',
            ServiceType.perm),
        serviceId: 'svc_perm',
        startUtc: baseDay.add(const Duration(days: 1, hours: 11)).toUtc(),
        durationMinutes: 90,
        clientName: 'Eden Rose',
        clientPhone: '555-0199',
        notes: 'Soft waves',
        status: AppointmentStatus.booked,
      ),
    ];
  }

  String _appointmentId(
    DateTime day,
    int hour,
    int minute,
    String initials,
    ServiceType type,
  ) {
    final y = day.year.toString().padLeft(4, '0');
    final m = day.month.toString().padLeft(2, '0');
    final d = day.day.toString().padLeft(2, '0');
    final hh = hour.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    return 'apt_$y$m$d' '_$hh$mm' '_$initials' '_${type.name}';
  }
}
