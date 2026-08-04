import 'package:flutter/material.dart';
import 'package:flutter_assignment/features/simulations/models/simulation_item.dart';
import 'package:flutter_assignment/features/simulations/widgets/simulation_card.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SimulationCard', () {
    const SimulationItem simulation = SimulationItem(
      title: 'Balancing Act',
      description: 'Explore balance, torque, and mass.',
      entryPoint: 'balancing_act.html',
      icon: Icons.balance,
    );

    testWidgets('displays simulation information', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SimulationCard(simulation: simulation, onTap: () {}),
          ),
        ),
      );

      expect(find.text('Balancing Act'), findsOneWidget);
      expect(find.text('Explore balance, torque, and mass.'), findsOneWidget);
      expect(find.byIcon(Icons.balance), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('calls callback when tapped', (WidgetTester tester) async {
      bool wasTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SimulationCard(
              simulation: simulation,
              onTap: () {
                wasTapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Balancing Act'));
      await tester.pump();

      expect(wasTapped, isTrue);
    });
  });
}
