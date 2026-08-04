import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/simulations/screens/simulation_home_screen.dart';

class OfflineSimulationsApp extends StatelessWidget {
  const OfflineSimulationsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline Simulations',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SimulationHomeScreen(),
    );
  }
}
