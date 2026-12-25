import 'package:flutter_test/flutter_test.dart';
import 'package:twenty_forty_eight/app.dart';

void main() {
  testWidgets('renders the 2048 game screen', (WidgetTester tester) async {
    await tester.pumpWidget(const TwentyFortyEightApp());

    expect(find.text('2048'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('BEST'), findsOneWidget);
    expect(find.text('Restart'), findsOneWidget);
    expect(find.text('HOW TO PLAY'), findsOneWidget);
  });
}
