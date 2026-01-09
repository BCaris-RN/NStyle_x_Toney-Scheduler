import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/app.dart';
import '../../scheduling/models/models.dart';
import '../../scheduling/utils/insights.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final repository = AppRepository.of(context);
    final dayLabel = DateFormat('EEE, MMM d').format(_selectedDay);
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => setState(() {
                    _selectedDay = _selectedDay.subtract(const Duration(days: 1));
                  }),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    dayLabel,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    _selectedDay = _selectedDay.add(const Duration(days: 1));
                  }),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<Service>>(
              future: repository.listServices(),
              builder: (context, serviceSnapshot) {
                final services = serviceSnapshot.data ?? const <Service>[];
                return FutureBuilder<List<Appointment>>(
                  future: repository.listAppointmentsForDay(_selectedDay),
                  builder: (context, appointmentSnapshot) {
                    final appointments = appointmentSnapshot.data ?? const <Appointment>[];
                    final insights = buildDailyInsights(
                      appointments: appointments,
                      services: services,
                    );
                    return Expanded(
                      child: ListView(
                        children: [
                          Card(
                            child: ListTile(
                              title: const Text('Total booked minutes'),
                              trailing: Text('${insights.totalMinutes} min'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: ListTile(
                              title: const Text('Total revenue'),
                              trailing: Text(_money(insights.totalRevenueCents)),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text('By service', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          ...ServiceType.values.map((type) {
                            final amount = insights.byServiceType[type] ?? 0;
                            return Card(
                              child: ListTile(
                                title: Text(serviceTypeLabel(type)),
                                trailing: Text(_money(amount)),
                              ),
                            );
                          }),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _money(int cents) {
    final formatter = NumberFormat.simpleCurrency();
    return formatter.format(cents / 100);
  }
}
