import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/user_session_provider.dart';
import '../../../core/services/tts_service.dart';
import '../../../shared/widgets/accessibility/accessible_header.dart';
import '../../../shared/widgets/accessibility/accessible_big_button.dart';
import '../../../shared/widgets/accessibility/accessible_step_indicator.dart';
import 'voice_reason_screen.dart';

class AccessibleIdentificationScreen extends ConsumerStatefulWidget {
  const AccessibleIdentificationScreen({super.key});

  @override
  ConsumerState<AccessibleIdentificationScreen> createState() =>
      _AccessibleIdentificationScreenState();
}

enum _IdStep { choose, voiceCapture, voiceConfirm, savedData }

class _AccessibleIdentificationScreenState
    extends ConsumerState<AccessibleIdentificationScreen> {
  _IdStep _step = _IdStep.choose;
  final _tts = TtsService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tts.speak(
        'Por favor, diga o escriba su número de carnet de identidad.',
        context: context,
      );
    });
  }

  void _proceed() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const VoiceReasonScreen()),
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
              child: AccessibleStepIndicator(total: 5, current: 0),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: _buildStep(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case _IdStep.choose:
        return _buildChoose();
      case _IdStep.voiceCapture:
        return _buildVoiceCapture();
      case _IdStep.voiceConfirm:
        return _buildVoiceConfirm();
      case _IdStep.savedData:
        return _buildSavedData();
    }
  }

  Widget _buildChoose() {
    final user = ref.watch(userSessionProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Identificación',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '¿Cómo desea identificarse?',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 28),
        AccessibleBigButton(
          label: 'Decir mi CI',
          subtitle: 'Diga su número en voz alta',
          icon: Icons.mic,
          backgroundColor: AppColors.yellowVoice,
          textColor: AppColors.textPrimary,
          onTap: () => setState(() => _step = _IdStep.voiceCapture),
        ),
        const SizedBox(height: 16),
        AccessibleBigButton(
          label: 'Escribir mi CI',
          subtitle: 'Use el teclado',
          icon: Icons.keyboard,
          backgroundColor: AppColors.bluePrimary,
          textColor: Colors.white,
          onTap: () => setState(() => _step = _IdStep.voiceCapture),
        ),
        if (user != null) ...[
          const SizedBox(height: 16),
          AccessibleBigButton(
            label: 'Usar mis datos guardados',
            subtitle: user.fullName,
            icon: Icons.person,
            backgroundColor: AppColors.greenConfirm,
            textColor: Colors.white,
            onTap: () => setState(() => _step = _IdStep.savedData),
          ),
        ],
      ],
    );
  }

  Widget _buildVoiceCapture() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Identificación',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 32),
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: AppColors.yellowVoice,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.yellowVoice.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 6),
              )
            ],
          ),
          child: const Icon(Icons.mic, color: AppColors.textPrimary, size: 70),
        ),
        const SizedBox(height: 24),
        const Text(
          'Diga su número de CI',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 40),
        GestureDetector(
          onTap: () {
            _tts.speak('CI detectado. Confirme si es correcto.', context: context);
            setState(() => _step = _IdStep.voiceConfirm);
          },
          child: Container(
            width: double.infinity,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.bluePrimary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Text(
                'Simular captura de CI',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => setState(() => _step = _IdStep.choose),
          child: const Text(
            'Volver',
            style: TextStyle(fontSize: 18, color: AppColors.bluePrimary),
          ),
        ),
      ],
    );
  }

  Widget _buildVoiceConfirm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Identificación',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.greenConfirm, width: 2),
          ),
          child: const Column(
            children: [
              Icon(Icons.badge, color: AppColors.bluePrimary, size: 48),
              SizedBox(height: 12),
              Text(
                'CI detectado',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '14426615',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  letterSpacing: 4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          '¿Es correcto?',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: _proceed,
          child: Container(
            width: double.infinity,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.greenConfirm,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 32),
                SizedBox(width: 12),
                Text(
                  'Sí, soy yo',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => setState(() => _step = _IdStep.voiceCapture),
          child: Container(
            width: double.infinity,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.redEmergency, width: 2.5),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.refresh, color: AppColors.redEmergency, size: 28),
                SizedBox(width: 12),
                Text(
                  'No, repetir',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.redEmergency,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSavedData() {
    final user = ref.watch(userSessionProvider);
    if (user == null) {
      return const Center(child: Text('Sin datos guardados'));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Identificación',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.bluePrimary, width: 2),
          ),
          child: Column(
            children: [
              const Icon(Icons.person, color: AppColors.bluePrimary, size: 56),
              const SizedBox(height: 12),
              Text(
                user.fullName,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'CI: ${user.ci}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              if (user.preferredCenter != null && user.preferredCenter!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    user.preferredCenter!,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          '¿Es usted?',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: _proceed,
          child: Container(
            width: double.infinity,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.greenConfirm,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 32),
                SizedBox(width: 12),
                Text(
                  'Sí, soy yo',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => setState(() => _step = _IdStep.choose),
          child: Container(
            width: double.infinity,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.redEmergency, width: 2.5),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cancel_outlined, color: AppColors.redEmergency, size: 28),
                SizedBox(width: 12),
                Text(
                  'No soy yo',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.redEmergency,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
