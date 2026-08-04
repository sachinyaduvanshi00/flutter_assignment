import 'package:flutter/material.dart';

import '../data/simulation_catalog.dart';
import '../models/simulation_item.dart';
import '../widgets/simulation_card.dart';

class SimulationHomeScreen extends StatelessWidget {
  const SimulationHomeScreen({super.key});

  void _handleSimulationTap(BuildContext context, SimulationItem simulation) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${simulation.title} selected')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Offline Simulations')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: SimulationCatalog.simulations.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (BuildContext context, int index) {
            final SimulationItem simulation =
                SimulationCatalog.simulations[index];

            return SimulationCard(
              simulation: simulation,
              onTap: () => _handleSimulationTap(context, simulation),
            );
          },
        ),
      ),
    );
  }
}
