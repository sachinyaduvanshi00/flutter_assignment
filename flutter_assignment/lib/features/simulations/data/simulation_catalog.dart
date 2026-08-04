import 'package:flutter/material.dart';

import '../models/simulation_item.dart';

abstract final class SimulationCatalog {
  static const List<SimulationItem> simulations = <SimulationItem>[
    SimulationItem(
      title: 'Balancing Act',
      description: 'Explore balance, torque, and mass.',
      entryPoint: 'balancing_act.html',
      icon: Icons.balance,
    ),
    SimulationItem(
      title: 'Respiratory System Explorer',
      description: 'Explore the human respiratory system in 3D.',
      entryPoint: 'respiratory_system/index.html',
      icon: Icons.air,
    ),
  ];
}
