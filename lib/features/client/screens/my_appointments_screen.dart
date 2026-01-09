import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/app.dart';
import '../../scheduling/data/scheduling_repository.dart';
import '../../scheduling/models/models.dart';
import '../data/profile_store.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  String _clientName = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final store = ClientProfileStore(prefs);
    if (!mounted) return;
    setState(() => _clientName = store.name);
  }

  @override
  Widget build(BuildContext context) {
    final repository = AppRepository.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('My Appointments')),
      body: FutureBuilder<List<Service>>(
        future: repository.listServices(),
        builder: (context, serviceSnapshot) {
          final services = serviceSnapshot.data ?? const <Service>[];
          return FutureBuilder<List<Appointment>>(
            future: _loadUpcomingAppointments(repository),
            builder: (context, appointmentSnapshot) {
              final appointments = appointmentSnapshot.data ?? const <Appointment>[];
              final filtered = _clientName.trim().isEmpty
                  ? appointments
                  : appointments
                      .where((a) => a.clientName.toLowerCase() == _clientName.toLowerCase())
                      .toList();
              filtered.sort((a, b) => a.startUtc.compareTo(b.startUtc));
              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    _clientName.trim().isEmpty
                        ? 'No upcoming appointments.'
                        : 'No upcoming appointments for $_clientName.',
                  ),
                );
              }
              final serviceMap = {for (final s in services) s.id: s};
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: filtered.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final appointment = filtered[index];
                  final service = serviceMap[appointment.serviceId];
                  final startLocal = appointment.startUtc.toLocal();
                  return Card(
                    child: ListTile(
                      title: Text(service?.name ?? 'Service'),
                      subtitle: Text(
                        '${DateFormat('EEE, MMM d · h:mm a').format(startLocal)} '
                        '· ${appointment.durationMinutes} min',
                      ),
                      trailing: Text(appointment.status.name),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<List<Appointment>> _loadUpcomingAppointments(
    SchedulingRepository repository,
  ) async {
    final today = DateTime.now();
    final appointments = <Appointment>[];
    for (var offset = 0; offset < 30; offset++) {
      final day = DateTime(today.year, today.month, today.day + offset);
      final dayAppointments = await repository.listAppointmentsForDay(day);
      appointments.addAll(dayAppointments);
    }
    appointments.sort((a, b) => a.startUtc.compareTo(b.startUtc));
    return appointments;
  }
}
