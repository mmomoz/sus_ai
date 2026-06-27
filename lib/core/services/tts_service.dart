import 'package:flutter/material.dart';

class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  bool _enabled = true;

  void setEnabled(bool value) => _enabled = value;

  Future<void> speak(String text, {BuildContext? context}) async {
    if (!_enabled) return;
    debugPrint('[TTS] $text');
    if (context != null && context.mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.volume_up, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
            ],
          ),
          backgroundColor: const Color(0xFF005A9C),
          duration: Duration(seconds: _estimateDuration(text)),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> stop() async => debugPrint('[TTS] Stopped');

  int _estimateDuration(String text) {
    final wordCount = text.split(' ').length;
    return (wordCount / 2.5).ceil().clamp(2, 8);
  }
}
