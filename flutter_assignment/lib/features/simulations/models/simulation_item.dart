import 'package:flutter/material.dart';

class SimulationItem {
  const SimulationItem({
    required this.title,
    required this.description,
    required this.entryPoint,
    required this.icon,
  });

  final String title;
  final String description;
  final String entryPoint;
  final IconData icon;
}
