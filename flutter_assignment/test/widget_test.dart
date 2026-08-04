import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_assignment/app/offline_simulations_app.dart';

void main() {
  testWidgets(
    'displays the simulation library screen',
        (WidgetTester tester) async {
      await tester.pumpWidget(const OfflineSimulationsApp());

      expect(find.text('Offline Simulations'), findsOneWidget);
      expect(find.text('Simulation Library'), findsOneWidget);
      expect(
        find.text(
          'The available offline simulations will appear here.',
        ),
        findsOneWidget,
      );
    },
  );
}