import 'dart:io';

import 'package:flutter/material.dart';

import '../data/simulation_catalog.dart';
import '../models/simulation_item.dart';
import '../services/simulation_asset_service.dart';
import '../widgets/simulation_card.dart';
import 'simulation_webview_screen.dart';

class SimulationHomeScreen extends StatefulWidget {
  const SimulationHomeScreen({super.key});

  @override
  State<SimulationHomeScreen> createState() => _SimulationHomeScreenState();
}

class _SimulationHomeScreenState extends State<SimulationHomeScreen> {
  final SimulationAssetService _assetService = SimulationAssetService();

  late final Future<Directory> _assetPreparation;

  @override
  void initState() {
    super.initState();

    _assetPreparation = _assetService.prepareSimulationFiles();
  }

  Future<void> _openSimulation(SimulationItem simulation) async {
    try {
      await _assetPreparation;

      if (!mounted) {
        return;
      }

      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (BuildContext context) {
            return SimulationWebViewScreen(simulation: simulation);
          },
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to prepare simulation files: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Offline Simulations')),
      body: FutureBuilder<Directory>(
        future: _assetPreparation,
        builder: (BuildContext context, AsyncSnapshot<Directory> snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Preparing simulation files...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Simulation files could not be prepared.\n\n'
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return SafeArea(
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
                    _openSimulation(simulation);
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
