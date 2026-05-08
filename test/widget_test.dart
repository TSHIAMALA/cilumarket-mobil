import 'package:flutter_test/flutter_test.dart';
import 'package:cilumarket_mobile/main.dart';

void main() {
  testWidgets('CiluMarket app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const CiluMarketApp());
    // Vérifie que l'app se lance sans erreur
    expect(find.text('CiluMarket'), findsOneWidget);
  });
}
