import 'package:flutter_test/flutter_test.dart';
import 'package:bike_diary/main.dart';

void main() {
  testWidgets('App starts with LoginScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const BikeDiaryApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('Щоденник велосипедиста'), findsWidgets);
  });
}
