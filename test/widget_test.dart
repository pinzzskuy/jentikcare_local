import 'package:flutter_test/flutter_test.dart';
import 'package:jentikcare_local/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const JentikApp());
    expect(find.byType(LoginPage), findsOneWidget);
  });
}
