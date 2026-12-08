import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';

import '../models.dart';

class LocalStore {
  static const _fileName = 'recordings.json';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _recordings =>
      _firestore.collection('recordings');

  // Local JSON backup file.
  Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();

    return File('${directory.path}/$_fileName');
  }

  // Read recordings from Firebase.
  // If Firebase is unavailable or empty, use local backup.
  Future<List<Recording>> readRecordings() async {
    try {
      final snapshot = await _recordings
          .orderBy('recordedAt', descending: true)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final recordings = snapshot.docs.map((doc) {
          return Recording.fromJson(doc.data());
        }).toList();

        // Update local backup.
        await writeRecordings(recordings);

        return recordings;
      }
    } catch (e) {
      debugPrint('Firebase read failed: $e');
    }

    // Fall back to local recordings.
    return _readLocalRecordings();
  }

  // Read local JSON backup.
  Future<List<Recording>> _readLocalRecordings() async {
    final file = await _getFile();

    if (!await file.exists()) {
      return [];
    }

    final raw = await file.readAsString();

    final List list = jsonDecode(raw) as List;

    return list.map((e) {
      return Recording.fromJson(e as Map<String, dynamic>);
    }).toList();
  }

  // Upload WAV file and save metadata to Firestore.
  Future<Recording> saveRecording(Recording recording) async {
    final file = File(recording.filePath);

    if (!await file.exists()) {
      throw Exception('Recording audio file does not exist.');
    }

    // Upload audio to Firebase Storage.
    final audioRef = _storage.ref().child('recordings/${recording.id}.wav');

    await audioRef.putFile(file, SettableMetadata(contentType: 'audio/wav'));

    // Get downloadable audio URL.
    final downloadUrl = await audioRef.getDownloadURL();

    // Attach URL to recording.
    final updatedRecording = recording.copyWith(audioUrl: downloadUrl);

    // Save recording information to Firestore.
    await _recordings.doc(recording.id).set(updatedRecording.toJson());

    debugPrint('Recording uploaded to Firebase: ${recording.id}');

    return updatedRecording;
  }

  // Save local JSON backup.
  Future<void> writeRecordings(List<Recording> recordings) async {
    final file = await _getFile();

    final encoded = jsonEncode(recordings.map((e) => e.toJson()).toList());

    await file.writeAsString(encoded);
  }

  // Delete recording from Firebase.
  Future<void> deleteRecording(Recording recording) async {
    // Delete the audio file from Storage.
    final audioRef = _storage.ref().child('recordings/${recording.id}.wav');

    try {
      await audioRef.delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') {
        rethrow;
      }
    }

    // Delete metadata from Firestore.
    await _recordings.doc(recording.id).delete();

    debugPrint('Recording deleted from Firebase: ${recording.id}');
  }
}
