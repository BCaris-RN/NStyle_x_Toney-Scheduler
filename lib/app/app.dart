import 'package:flutter/material.dart';

import '../features/scheduling/data/scheduling_repository.dart';
import 'router.dart';
import 'theme.dart';

class NStyleApp extends StatelessWidget {
  const NStyleApp({super.key, required this.repository});

  final SchedulingRepository repository;

  @override
  Widget build(BuildContext context) {
    return AppRepository(
      repository: repository,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'NStyle by Toney',
        theme: buildNStyleTheme(),
        routerConfig: AppRouter.router,
      ),
    );
  }
}

class AppRepository extends InheritedWidget {
  const AppRepository({
    super.key,
    required this.repository,
    required super.child,
  });

  final SchedulingRepository repository;

  static SchedulingRepository of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppRepository>();
    if (scope == null) {
      throw StateError('AppRepository not found in widget tree');
    }
    return scope.repository;
  }

  @override
  bool updateShouldNotify(covariant AppRepository oldWidget) {
    return oldWidget.repository != repository;
  }
}
