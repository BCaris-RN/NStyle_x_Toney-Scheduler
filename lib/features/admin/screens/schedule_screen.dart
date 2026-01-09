import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../app/app.dart';
import '../../scheduling/models/models.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final repository = AppRepository.of(context);
    final day = _selectedDay ?? DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: TableCalendar(
                  focusedDay: _focusedDay,
                  firstDay: DateTime.now().subtract(const Duration(days: 365)),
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
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<Service>>(
                future: repository.listServices(),
                builder: (context, serviceSnapshot) {
                  final services = serviceSnapshot.data ?? const <Service>[];
                  return FutureBuilder<List<Appointment>>(
                    future: repository.listAppointmentsForDay(day),
                    builder: (context, snapshot) {
                      final appointments = snapshot.data ?? const <Appointment>[];
                      final dayLabel = DateFormat('EEE, MMM d').format(day);
                      if (appointments.isEmpty) {
                        return _EmptyState(dayLabel: dayLabel);
                      }
                      return ListView.separated(
                        itemCount: appointments.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final appointment = appointments[index];
                          final service = services.firstWhere(
                            (s) => s.id == appointment.serviceId,
                            orElse: () => Service(
                              id: 'unknown',
                              type: ServiceType.haircut,
                              name: 'Service',
                              durationMinutes: appointment.durationMinutes,
                              priceCents: 0,
                              bufferMinutes: 0,
                            ),
                          );
                          final startLocal = appointment.startUtc.toLocal();
                          final timeLabel = DateFormat('h:mm a').format(startLocal);
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '$timeLabel · ${service.name}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(fontWeight: FontWeight.w600),
                                        ),
                                        const SizedBox(height: 6),
                                        Text('${appointment.clientName} · ${appointment.durationMinutes} min'),
                                        if (appointment.notes != null &&
                                            appointment.notes!.trim().isNotEmpty)
                                          Text(appointment.notes!),
                                      ],
                                    ),
                                  ),
                                  _StatusChip(status: appointment.status),
                                  const SizedBox(width: 8),
                                  PopupMenuButton<String>(
                                    onSelected: (value) async {
                                      if (value == 'cancel') {
                                        await repository.cancelAppointment(appointment.id);
                                      } else if (value == 'complete') {
                                        await repository.upsertAppointment(
                                          appointment.copyWith(status: AppointmentStatus.completed),
                                        );
                                      }
                                      if (!mounted) return;
                                      setState(() {});
                                    },
                                    itemBuilder: (context) => const [
                                      PopupMenuItem(
                                        value: 'complete',
                                        child: Text('Mark completed'),
                                      ),
                                      PopupMenuItem(
                                        value: 'cancel',
                                        child: Text('Cancel appointment'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final AppointmentStatus status;

  @override
  Widget build(BuildContext context) {
    final label = status.name[0].toUpperCase() + status.name.substring(1);
    final scheme = Theme.of(context).colorScheme;
    final color = switch (status) {
      AppointmentStatus.booked => scheme.secondaryContainer,
      AppointmentStatus.cancelled => scheme.errorContainer,
      AppointmentStatus.completed => scheme.tertiaryContainer,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.dayLabel});

  final String dayLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('No appointments for $dayLabel'),
    );
  }
}
