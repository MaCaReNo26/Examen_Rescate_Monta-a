import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

class AlarmSoundService {
  final AudioPlayer _player = AudioPlayer();

  Future<void> playEmergencyAlarm() async {
    try {
      final bytes = _generateBeepWavBytes();
      await _player.stop();
      await _player.play(BytesSource(bytes));
    } catch (_) {}
  }

  Uint8List _generateBeepWavBytes() {
    const sampleRate = 22050;
    const durationSec = 1;
    const numSamples = sampleRate * durationSec;
    final byteData = ByteData(44 + numSamples * 2);

    void writeString(int offset, String s) {
      for (int i = 0; i < s.length; i++) {
        byteData.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeString(0, 'RIFF');
    byteData.setUint32(4, 36 + numSamples * 2, Endian.little);
    writeString(8, 'WAVE');
    writeString(12, 'fmt ');
    byteData.setUint32(16, 16, Endian.little);
    byteData.setUint16(20, 1, Endian.little);
    byteData.setUint16(22, 1, Endian.little);
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little);
    byteData.setUint16(32, 2, Endian.little);
    byteData.setUint16(34, 16, Endian.little);
    writeString(36, 'data');
    byteData.setUint32(40, numSamples * 2, Endian.little);

    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final freq = (t * 4).floor().isEven ? 880.0 : 660.0;
      final sample = (sin(2 * pi * freq * t) * 24000).round();
      byteData.setInt16(44 + i * 2, sample, Endian.little);
    }

    return byteData.buffer.asUint8List();
  }

  void dispose() {
    _player.dispose();
  }
}