import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/app.dart';
import '../../scheduling/data/scheduling_repository.dart';
import '../../scheduling/models/models.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  @override
  Widget build(BuildContext context) {
    final repository = AppRepository.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Services')),
      body: FutureBuilder<List<Service>>(
        future: repository.listServices(),
        builder: (context, snapshot) {
          final services = snapshot.data ?? const <Service>[];
          if (services.isEmpty) {
            return const Center(child: Text('No services configured.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: services.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final service = services[index];
              return Card(
                child: ListTile(
                  title: Text(service.name),
                  subtitle: Text(
                    '${service.durationMinutes} min · ${_priceLabel(service.priceCents)}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _editService(context, repository, service),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _priceLabel(int cents) {
    final formatter = NumberFormat.simpleCurrency();
    return formatter.format(cents / 100);
  }

  Future<void> _editService(
    BuildContext context,
    SchedulingRepository repository,
    Service service,
  ) async {
    final durationController = TextEditingController(
      text: service.durationMinutes.toString(),
    );
    final priceController = TextEditingController(
      text: (service.priceCents / 100).toStringAsFixed(0),
    );
    final bufferController = TextEditingController(
      text: service.bufferMinutes.toString(),
    );
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit ${service.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Duration (minutes)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price (USD)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bufferController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Buffer (minutes)'),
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
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result != true) {
      return;
    }

    final duration = int.tryParse(durationController.text) ?? service.durationMinutes;
    final priceDollars = double.tryParse(priceController.text) ?? (service.priceCents / 100);
    final buffer = int.tryParse(bufferController.text) ?? service.bufferMinutes;
    final updated = service.copyWith(
      durationMinutes: duration,
      priceCents: (priceDollars * 100).round(),
      bufferMinutes: buffer,
    );
    await repository.upsertService(updated);
    if (!mounted) return;
    setState(() {});
  }
}
