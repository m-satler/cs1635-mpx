import 'package:flutter_test/flutter_test.dart';
import 'package:birdsong/app.dart';

void main() {
  testWidgets('BirdSong app launches', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.pump();

    expect(find.text('BirdSong'), findsOneWidget);
  });
}
