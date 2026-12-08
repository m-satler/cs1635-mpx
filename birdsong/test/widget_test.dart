import 'package:flutter_test/flutter_test.dart';
import 'package:birdsong/app.dart';
import 'package:birdsong/services/birdnet_service.dart';
import 'package:birdsong/services/bird_label_service.dart';

void main() {
  testWidgets('BirdSong app loads', (tester) async {
    final birdNet = BirdNetService();
    final labels = BirdLabelService();

    await tester.pumpWidget(MyApp(birdNet: birdNet, labels: labels));

    await tester.pump();

    expect(find.text('BirdSong'), findsOneWidget);
  });
}
