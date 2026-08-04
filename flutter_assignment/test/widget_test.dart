import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_assignment/app/offline_simulations_app.dart';

void main() {
  testWidgets('displays available simulations', (WidgetTester tester) async {
    await tester.pumpWidget(const OfflineSimulationsApp());

    expect(find.text('Offline Simulations'), findsOneWidget);
    expect(find.text('Balancing Act'), findsOneWidget);
    expect(find.text('Respiratory System Explorer'), findsOneWidget);
  });

  testWidgets('shows selected simulation message', (WidgetTester tester) async {
    await tester.pumpWidget(const OfflineSimulationsApp());

    await tester.tap(find.text('Balancing Act'));
    await tester.pump();

    expect(find.text('Balancing Act selected'), findsOneWidget);
  });
}
