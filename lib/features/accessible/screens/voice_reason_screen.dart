import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/services/voice_service.dart';
import '../../../shared/widgets/accessibility/accessible_header.dart';
import '../../../shared/widgets/accessibility/accessible_step_indicator.dart';
import 'emergency_check_screen.dart';

class VoiceReasonScreen extends StatefulWidget {
  const VoiceReasonScreen({super.key});

  @override
  State<VoiceReasonScreen> createState() => _VoiceReasonScreenState();
}

class _VoiceReasonScreenState extends State<VoiceReasonScreen> {
  final _tts = TtsService();
  final _voice = VoiceService();
  bool _isListening = false;
  String? _detectedPhrase;

  static const _examplePhrases = [
    'Quiero control de presión',
    'Me duele la cabeza',
    'Necesito control de diabetes',
    'Me duele una muela',
    'Necesito una cita médica',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tts.speak(
        'Presione el botón y dígame qué necesita. '
        'Por ejemplo: me duele la cabeza, quiero control de presión o necesito una cita médica.',
        context: context,
      );
    });
  }

  Future<void> _startListening() async {
    setState(() {
      _isListening = true;
      _detectedPhrase = null;
    });
    final result = await _voice.startListening();
    if (!mounted) return;
    setState(() {
      _isListening = false;
      _detectedPhrase = result;
    });
    if (result != null) _navigateWithPhrase(result);
  }

  void _selectExample(String phrase) {
    setState(() => _detectedPhrase = phrase);
    _navigateWithPhrase(phrase);
  }

  void _navigateWithPhrase(String phrase) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EmergencyCheckScreen(voicePhrase: phrase),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      body: SafeArea(
        child: Column(
          children: [
            const AccessibleHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AccessibleStepIndicator(total: 5, current: 1),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Diga qué necesita',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Presione el botón y cuéntenos qué le pasa.',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 28),

                    GestureDetector(
                      onTap: _isListening ? null : _startListening,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: double.infinity,
                        height: 120,
                        decoration: BoxDecoration(
                          color: _isListening
                              ? AppColors.orangeAlert
                              : AppColors.yellowVoice,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.yellowVoice.withValues(alpha: 0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            )
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isListening ? Icons.mic : Icons.mic_none,
                              color: AppColors.textPrimary,
                              size: 44,
                            ),
                            const SizedBox(width: 16),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isListening ? 'Escuchando...' : 'Hablar',
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  _isListening
                                      ? 'Hable ahora'
                                      : 'Toque para hablar',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    const Text(
                      'O elija un ejemplo:',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),

                    ..._examplePhrases.map((phrase) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _selectExample(phrase),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 22, vertical: 18),
                              decoration: BoxDecoration(
                                color: AppColors.cardWhite,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _detectedPhrase == phrase
                                      ? AppColors.bluePrimary
                                      : const Color(0xFFE2E8F0),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  )
                                ],
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.record_voice_over,
                                    color: AppColors.bluePrimary,
                                    size: 26,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      phrase,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: AppColors.bluePrimary,
                                    size: 28,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
