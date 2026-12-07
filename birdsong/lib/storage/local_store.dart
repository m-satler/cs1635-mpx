import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models.dart';

class LocalStore {
  static const _fileName = 'recordings.json';

  Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();

    return File('${directory.path}/$_fileName');
  }

  // Read saved recordings
  Future<List<Recording>> readRecordings() async {
    final file = await _getFile();

    if (!await file.exists()) {
      return [];
    }

    final raw = await file.readAsString();

    final List list = jsonDecode(raw) as List;

    return list
        .map((e) => Recording.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Save recordings
  Future<void> writeRecordings(List<Recording> recordings) async {
    final file = await _getFile();

    final encoded = jsonEncode(recordings.map((e) => e.toJson()).toList());

    await file.writeAsString(encoded);
  }
}
