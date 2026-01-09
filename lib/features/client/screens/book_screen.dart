import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../app/app.dart';
import '../../scheduling/data/scheduling_repository.dart';
import '../../scheduling/models/models.dart';
import '../../scheduling/utils/slot_generator.dart';
import '../data/profile_store.dart';

class BookScreen extends StatefulWidget {
  const BookScreen({super.key});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  Service? _selectedService;
  String _clientName = '';
  String _clientPhone = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final store = ClientProfileStore(prefs);
    if (!mounted) return;
    setState(() {
      _clientName = store.name;
      _clientPhone = store.phone;
    });
  }

  @override
  Widget build(BuildContext context) {
    final repository = AppRepository.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment')),
      body: FutureBuilder<List<Service>>(
        future: repository.listServices(),
        builder: (context, serviceSnapshot) {
          final services = serviceSnapshot.data ?? const <Service>[];
          _selectedService ??= services.isNotEmpty ? services.first : null;
          if (services.isEmpty) {
            return const Center(child: Text('No services available.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: DropdownButtonFormField<Service>(
                    initialValue: _selectedService,
                    decoration: const InputDecoration(labelText: 'Service'),
                    items: services
                        .map(
                          (service) => DropdownMenuItem(
                            value: service,
                            child: Text(service.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _selectedService = value),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: TableCalendar(
                    focusedDay: _focusedDay,
                    firstDay: DateTime.now(),
                    lastDay: DateTime.now().add(const Duration(days: 365)),
                    selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('Openings', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              FutureBuilder<Availability>(
                future: repository.loadAvailability(),
                builder: (context, availabilitySnapshot) {
                  final availability = availabilitySnapshot.data;
                  if (availability == null || _selectedService == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return FutureBuilder<List<Appointment>>(
                    future: repository.listAppointmentsForDay(_selectedDay),
                    builder: (context, appointmentSnapshot) {
                      final appointments = appointmentSnapshot.data ?? const <Appointment>[];
                      final slots = generateAvailableSlots(
                        dayLocal: _selectedDay,
                        service: _selectedService!,
                        availability: availability,
                        appointments: appointments,
                      );
                      if (slots.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text('No openings available.'),
                        );
                      }
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: slots.map((slot) {
                          final label = DateFormat('h:mm a').format(slot);
                          return ActionChip(
                            label: Text(label),
                            onPressed: () => _confirmBooking(
                              context,
                              repository,
                              slot,
                              _selectedService!,
                            ),
                          );
                        }).toList(),
                      );
                    },
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmBooking(
    BuildContext context,
    SchedulingRepository repository,
    DateTime slot,
    Service service,
  ) async {
    final nameController = TextEditingController(text: _clientName);
    final phoneController = TextEditingController(text: _clientPhone);
    final notesController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Confirm ${service.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(labelText: 'Notes (optional)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Book'),
            ),
          ],
        );
      },
    );

    if (result != true) return;

    final name = nameController.text.trim().isEmpty ? 'Guest' : nameController.text.trim();
    final phone = phoneController.text.trim();
    final notes = notesController.text.trim();
    final appointment = Appointment(
      id: _buildAppointmentId(slot, name, service.type),
      serviceId: service.id,
      startUtc: slot.toUtc(),
      durationMinutes: service.durationMinutes,
      clientName: name,
      clientPhone: phone.isEmpty ? null : phone,
      notes: notes.isEmpty ? null : notes,
      status: AppointmentStatus.booked,
    );
    await repository.upsertAppointment(appointment);

    final prefs = await SharedPreferences.getInstance();
    final store = ClientProfileStore(prefs);
    await store.save(name: name, phone: phone);

    if (!mounted) return;
    setState(() {
      _clientName = name;
      _clientPhone = phone;
    });
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Appointment booked.')),
    );
  }

  String _buildAppointmentId(DateTime startLocal, String name, ServiceType type) {
    final initials = name.trim().isEmpty
        ? 'NA'
        : name
            .trim()
            .split(RegExp(r'\s+'))
            .map((part) => part.isNotEmpty ? part[0] : '')
            .join()
            .toUpperCase();
    final date = DateFormat('yyyyMMdd_HHmm').format(startLocal);
    final safeInitials = initials.isEmpty ? 'NA' : initials;
    return 'apt_${date}_${safeInitials}_${type.name}';
  }
}
