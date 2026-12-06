import 'package:flutter/services.dart';

class BirdLabelService {
  List<String> _labels = [];

  List<String> get labels => List.unmodifiable(_labels);

  Future<void> loadLabels() async {
    try {
      final data = await rootBundle.load('assets/models/labels.csv');

      final csv = String.fromCharCodes(data.buffer.asUint8List());

      final lines = csv.split('\n');

      final loadedLabels = <String>[];

      for (final line in lines.skip(1)) {
        if (line.trim().isEmpty) continue;

        final cols = line.split(',');

        if (cols.length > 3) {
          loadedLabels.add(cols[3].trim());
        }
      }

      _labels = loadedLabels;
    } catch (e) {
      print(e);
      rethrow;
    }
  }

  String getLabel(int index) {
    if (index < 0 || index >= _labels.length) {
      throw RangeError(
        'Invalid BirdNET label index: $index '
        '(label count: ${_labels.length})',
      );
    }

    return _labels[index];
  }
}
