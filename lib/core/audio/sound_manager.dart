import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class SoundManager {
  SoundManager({bool muted = false}) : _muted = muted;

  final AudioPlayer _player = AudioPlayer();
  bool _muted;

  Uint8List? _diceBytes;
  Uint8List? _moveBytes;
  Uint8List? _hitBytes;
  Uint8List? _bearOffBytes;
  Uint8List? _winBytes;
  Uint8List? _loseBytes;

  bool get isMuted => _muted;

  void setMuted(bool muted) {
    _muted = muted;
  }

  Future<void> dispose() async {
    await _player.dispose();
  }

  void playDiceRoll() {
    HapticFeedback.lightImpact();
    if (_muted) return;
    _diceBytes ??= _synthesizeDiceRoll();
    _playBytes(_diceBytes!);
  }

  void playCheckerMove() {
    HapticFeedback.selectionClick();
    if (_muted) return;
    _moveBytes ??= _synthesizeWoodTap(startFreq: 240, endFreq: 80, durationMs: 85);
    _playBytes(_moveBytes!);
  }

  void playHit() {
    HapticFeedback.mediumImpact();
    if (_muted) return;
    _hitBytes ??= _synthesizeWoodTap(startFreq: 170, endFreq: 50, durationMs: 130);
    _playBytes(_hitBytes!);
  }

  void playBearOff() {
    HapticFeedback.lightImpact();
    if (_muted) return;
    _bearOffBytes ??= _synthesizeChime([523.25, 659.25], noteMs: 80);
    _playBytes(_bearOffBytes!);
  }

  void playVictory(bool won) {
    HapticFeedback.mediumImpact();
    if (_muted) return;
    if (won) {
      _winBytes ??= _synthesizeChime([392.0, 493.88, 587.33, 783.99], noteMs: 115);
      _playBytes(_winBytes!);
    } else {
      _loseBytes ??= _synthesizeChime([329.63, 293.66, 246.94], noteMs: 130);
      _playBytes(_loseBytes!);
    }
  }

  Future<void> _playBytes(Uint8List bytes) async {
    try {
      await _player.stop();
      await _player.play(BytesSource(bytes, mimeType: 'audio/wav'));
    } catch (_) {
      // Fail silently on restricted devices without interrupting gameplay.
    }
  }

  static Uint8List _synthesizeWoodTap({
    required double startFreq,
    required double endFreq,
    required int durationMs,
  }) {
    const sampleRate = 22050;
    final totalSamples = (sampleRate * durationMs) ~/ 1000;
    final samples = List<double>.filled(totalSamples, 0.0);
    var phase = 0.0;

    for (var i = 0; i < totalSamples; i++) {
      final t = i / totalSamples;
      final freq = startFreq + (endFreq - startFreq) * t;
      phase += 2 * pi * freq / sampleRate;
      final envelope = exp(-t * 6.5);
      samples[i] = sin(phase) * envelope * 0.65;
    }

    return _encodeWav(samples, sampleRate);
  }

  static Uint8List _synthesizeDiceRoll() {
    const sampleRate = 22050;
    const totalMs = 380;
    final totalSamples = (sampleRate * totalMs) ~/ 1000;
    final samples = List<double>.filled(totalSamples, 0.0);
    final rng = Random(42);
    const tapOffsetsMs = [0, 65, 135, 215, 295];

    for (var tapIdx = 0; tapIdx < tapOffsetsMs.length; tapIdx++) {
      final startSample = (sampleRate * tapOffsetsMs[tapIdx]) ~/ 1000;
      const tapLength = (sampleRate * 48) ~/ 1000;
      final baseFreq = 320.0 + tapIdx * 42.0 + rng.nextDouble() * 35.0;
      var phase = 0.0;

      for (var j = 0; j < tapLength && startSample + j < totalSamples; j++) {
        final t = j / tapLength;
        final freq = baseFreq - 180.0 * t;
        phase += 2 * pi * freq / sampleRate;
        final amp = (1.0 - tapIdx * 0.14) * exp(-t * 7.0) * 0.45;
        samples[startSample + j] += sin(phase) * amp;
      }
    }

    return _encodeWav(samples, sampleRate);
  }

  static Uint8List _synthesizeChime(List<double> notes, {required int noteMs}) {
    const sampleRate = 22050;
    final stepSamples = (sampleRate * noteMs) ~/ 1000;
    final decaySamples = (sampleRate * 260) ~/ 1000;
    final totalSamples = (notes.length - 1) * stepSamples + decaySamples;
    final samples = List<double>.filled(totalSamples, 0.0);

    for (var n = 0; n < notes.length; n++) {
      final start = n * stepSamples;
      final freq = notes[n];
      for (var j = 0; j < decaySamples && start + j < totalSamples; j++) {
        final t = j / decaySamples;
        final envelope = exp(-t * 5.0);
        samples[start + j] += sin(2 * pi * freq * j / sampleRate) * envelope * 0.28;
      }
    }

    return _encodeWav(samples, sampleRate);
  }

  static Uint8List _encodeWav(List<double> samples, int sampleRate) {
    final dataSize = samples.length * 2;
    final buffer = ByteData(44 + dataSize);

    // RIFF header
    buffer.setUint8(0, 0x52); // R
    buffer.setUint8(1, 0x49); // I
    buffer.setUint8(2, 0x46); // F
    buffer.setUint8(3, 0x46); // F
    buffer.setUint32(4, 36 + dataSize, Endian.little);
    buffer.setUint8(8, 0x57); // W
    buffer.setUint8(9, 0x41); // A
    buffer.setUint8(10, 0x56); // V
    buffer.setUint8(11, 0x45); // E

    // fmt chunk
    buffer.setUint8(12, 0x66); // f
    buffer.setUint8(13, 0x6D); // m
    buffer.setUint8(14, 0x74); // t
    buffer.setUint8(15, 0x20); // space
    buffer.setUint32(16, 16, Endian.little); // PCM chunk size
    buffer.setUint16(20, 1, Endian.little); // PCM format
    buffer.setUint16(22, 1, Endian.little); // Mono
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);

    // data chunk
    buffer.setUint8(36, 0x64); // d
    buffer.setUint8(37, 0x61); // a
    buffer.setUint8(38, 0x74); // t
    buffer.setUint8(39, 0x61); // a
    buffer.setUint32(40, dataSize, Endian.little);

    for (var i = 0; i < samples.length; i++) {
      final clamped = samples[i].clamp(-1.0, 1.0);
      buffer.setInt16(44 + i * 2, (clamped * 32767).round(), Endian.little);
    }

    return buffer.buffer.asUint8List();
  }
}
