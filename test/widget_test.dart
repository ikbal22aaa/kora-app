import 'package:flutter_test/flutter_test.dart';
import 'package:korajob_app/app.dart';

void main() {
  testWidgets('App starts successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const KoraJobApp());
    expect(find.text('KoraJob'), findsWidgets);
  });
}
