import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../data/simulation_catalog.dart';
import '../models/simulation_item.dart';
import '../services/local_simulation_server.dart';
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

  final LocalSimulationServer _server = LocalSimulationServer();

  late final Future<Uri> _initialization;

  @override
  void initState() {
    super.initState();

    _initialization = _initializeSimulations();
  }

  Future<Uri> _initializeSimulations() async {
    final Directory simulationDirectory = await _assetService
        .prepareSimulationFiles();

    return _server.start(rootDirectory: simulationDirectory);
  }

  Future<void> _openSimulation(SimulationItem simulation) async {
    try {
      final Uri baseUri = await _initialization;

      if (!mounted) {
        return;
      }

      final Uri simulationUri = baseUri.resolve(simulation.entryPoint);

      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (BuildContext context) {
            return SimulationWebViewScreen(
              simulation: simulation,
              uri: simulationUri,
            );
          },
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to open simulation: $error')),
      );
    }
  }

  @override
  void dispose() {
    unawaited(_server.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Offline Simulations')),
      body: FutureBuilder<Uri>(
        future: _initialization,
        builder: (BuildContext context, AsyncSnapshot<Uri> snapshot) {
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
                  'Simulation files could not be prepared.'
                  '\n\n${snapshot.error}',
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
