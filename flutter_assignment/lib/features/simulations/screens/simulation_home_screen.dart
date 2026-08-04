import 'package:flutter/material.dart';

import '../data/simulation_catalog.dart';
import '../models/simulation_item.dart';
import '../widgets/simulation_card.dart';
import 'simulation_webview_screen.dart';

class SimulationHomeScreen extends StatelessWidget {
  const SimulationHomeScreen({super.key});

  Future<void> _openSimulation(
    BuildContext context,
    SimulationItem simulation,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return SimulationWebViewScreen(simulation: simulation);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Offline Simulations')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: SimulationCatalog.simulations.length,
          separatorBuilder: (_, __) {
            return const SizedBox(height: 16);
          },
          itemBuilder: (BuildContext context, int index) {
            final SimulationItem simulation =
                SimulationCatalog.simulations[index];

            return SimulationCard(
              simulation: simulation,
              onTap: () {
                _openSimulation(context, simulation);
              },
            );
          },
        ),
      ),
    );
  }
}
