import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

class WavAudioReader {
  static Future<Float32List> readAudio(String filePath) async {
    final file = File(filePath);

    if (!await file.exists()) {
      throw Exception('Recording file does not exist: $filePath');
    }

    final bytes = await file.readAsBytes();

    if (bytes.length < 44) {
      throw Exception('Invalid or incomplete WAV file.');
    }

    final data = ByteData.sublistView(bytes);

    final riff = ascii.decode(bytes.sublist(0, 4));
    final wave = ascii.decode(bytes.sublist(8, 12));

    if (riff != 'RIFF' || wave != 'WAVE') {
      throw Exception('File is not a valid RIFF WAV file.');
    }

    int? channels;
    int? sampleRate;
    int? bitsPerSample;
    int? audioFormat;

    int? audioOffset;
    int? audioSize;

    int offset = 12;

    while (offset + 8 <= bytes.length) {
      final chunkId = ascii.decode(bytes.sublist(offset, offset + 4));

      final chunkSize = data.getUint32(offset + 4, Endian.little);

      final chunkStart = offset + 8;

      if (chunkStart + chunkSize > bytes.length) {
        throw Exception('Invalid WAV chunk size.');
      }

      if (chunkId == 'fmt ') {
        if (chunkSize < 16) {
          throw Exception('Invalid WAV format chunk.');
        }

        audioFormat = data.getUint16(chunkStart, Endian.little);

        channels = data.getUint16(chunkStart + 2, Endian.little);

        sampleRate = data.getUint32(chunkStart + 4, Endian.little);

        bitsPerSample = data.getUint16(chunkStart + 14, Endian.little);
      }

      if (chunkId == 'data') {
        audioOffset = chunkStart;
        audioSize = chunkSize;
      }

      offset = chunkStart + chunkSize + (chunkSize.isOdd ? 1 : 0);
    }

    if (channels == null ||
        sampleRate == null ||
        bitsPerSample == null ||
        audioFormat == null ||
        audioOffset == null ||
        audioSize == null) {
      throw Exception('WAV file is missing required audio information.');
    }

    if (sampleRate != 48000) {
      throw Exception('Expected 48000 Hz audio, received $sampleRate Hz.');
    }

    if (audioFormat != 1 || bitsPerSample != 16) {
      throw Exception(
        'Expected 16-bit PCM WAV. '
        'Format: $audioFormat, Bits: $bitsPerSample.',
      );
    }

    if (channels < 1) {
      throw Exception('Invalid number of channels.');
    }

    final bytesPerFrame = channels * 2;
    final frameCount = audioSize ~/ bytesPerFrame;

    final samples = Float32List(frameCount);

    for (int frame = 0; frame < frameCount; frame++) {
      double sum = 0;

      for (int channel = 0; channel < channels; channel++) {
        final sampleOffset =
            audioOffset + (frame * bytesPerFrame) + (channel * 2);

        final sample = data.getInt16(sampleOffset, Endian.little);

        sum += sample / 32768.0;
      }

      samples[frame] = sum / channels;
    }

    return samples;
  }
}
