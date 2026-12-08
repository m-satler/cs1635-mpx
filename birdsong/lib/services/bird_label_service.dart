import 'package:flutter/services.dart';

class BirdLabelService {
  List<String> _labels = [];

  List<String> get labels => List.unmodifiable(_labels);

  Future<void> loadLabels() async {
    final contents = await rootBundle.loadString('assets/models/label.txt');

    _labels = contents
        .split('\n')
        .map((line) => line.trim().replaceAll('\r', ''))
        .where((line) => line.isNotEmpty)
        .toList();

    if (_labels.length != 6362) {
      throw Exception(
        'Expected 6362 BirdNET labels, '
        'but loaded ${_labels.length}.',
      );
    }
  }

  String getLabel(int index) {
    if (index < 0 || index >= _labels.length) {
      throw RangeError('Invalid BirdNET label index: $index');
    }

    return _labels[index];
  }
}
