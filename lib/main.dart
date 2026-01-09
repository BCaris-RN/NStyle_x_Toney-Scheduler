import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'features/scheduling/data/local_scheduling_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final repository = LocalSchedulingRepository(prefs);
  await repository.ensureSeedData();
  runApp(NStyleApp(repository: repository));
}
