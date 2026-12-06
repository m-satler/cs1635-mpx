import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatted duration displays mm:ss', () {
    int durationSeconds = 125;

    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;

    final formatted =
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';

    expect(formatted, '02:05');
  });
}
