import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/services/accessible_agent_service.dart';
import '../../../shared/widgets/accessibility/accessible_header.dart';
import '../../../shared/widgets/accessibility/accessible_step_indicator.dart';
import 'genui_recommendation_screen.dart';
import 'accessible_emergency_screen.dart';
import 'caregiver_screen.dart';

class EmergencyCheckScreen extends StatefulWidget {
  final String voicePhrase;
  const EmergencyCheckScreen({super.key, required this.voicePhrase});

  @override
  State<EmergencyCheckScreen> createState() => _EmergencyCheckScreenState();
}

enum _CheckStep { question, isEmergency, notSure }

class _EmergencyCheckScreenState extends State<EmergencyCheckScreen> {
  _CheckStep _step = _CheckStep.question;
  final _tts = TtsService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tts.speak(
        'Antes de agendar, necesito saber si esto puede ser una emergencia.',
        context: context,
      );
    });
  }

  Future<void> _goToRecommendation() async {
    final recommendation = await AccessibleAgentService().classify(widget.voicePhrase);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GenuiRecommendationScreen(
          voicePhrase: widget.voicePhrase,
          recommendation: recommendation,
        ),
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
              child: AccessibleStepIndicator(total: 5, current: 2),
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
      case _CheckStep.question:
        return _buildQuestion();
      case _CheckStep.isEmergency:
        return _buildIsEmergency();
      case _CheckStep.notSure:
        return _buildNotSure();
    }
  }

  Widget _buildQuestion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Antes de continuar',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.orangeLight,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.orangeAlert, width: 2),
          ),
          child: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.orangeAlert, size: 32),
              SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Necesitamos saber si esto puede ser una emergencia.',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          '¿Tiene dolor fuerte en el pecho, dificultad para respirar, sangrado, desmayo, convulsiones o un dolor muy fuerte?',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 32),
        _bigBtn(
          label: 'Sí, es grave',
          icon: Icons.emergency,
          color: AppColors.redEmergency,
          onTap: () => setState(() => _step = _CheckStep.isEmergency),
        ),
        const SizedBox(height: 14),
        _bigBtn(
          label: 'No, quiero cita',
          icon: Icons.calendar_month,
          color: AppColors.bluePrimary,
          onTap: _goToRecommendation,
        ),
        const SizedBox(height: 14),
        _bigBtn(
          label: 'No sé',
          icon: Icons.help_outline,
          color: AppColors.yellowVoice,
          textColor: AppColors.textPrimary,
          onTap: () => setState(() => _step = _CheckStep.notSure),
        ),
      ],
    );
  }

  Widget _buildIsEmergency() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.redLight,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.redEmergency, width: 2.5),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.emergency, color: AppColors.redEmergency, size: 36),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Esto puede ser una emergencia.',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AppColors.redEmergency,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Text(
                'No espere una cita. Busque atención inmediata.',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _bigBtn(
          label: 'Llamar 168',
          icon: Icons.call,
          color: AppColors.redEmergency,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AccessibleEmergencyScreen()),
          ),
        ),
        const SizedBox(height: 14),
        _bigBtn(
          label: 'Ver hospital cercano',
          icon: Icons.local_hospital,
          color: AppColors.bluePrimary,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AccessibleEmergencyScreen()),
          ),
        ),
        const SizedBox(height: 14),
        _bigBtn(
          label: 'Avisar a mi familiar',
          icon: Icons.people,
          color: AppColors.greenConfirm,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CaregiverScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildNotSure() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'No está seguro',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Puede elegir una de estas opciones:',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 28),
        _bigBtn(
          label: 'Llamar 168',
          icon: Icons.call,
          color: AppColors.redEmergency,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AccessibleEmergencyScreen()),
          ),
        ),
        const SizedBox(height: 14),
        _bigBtn(
          label: 'Continuar con cita',
          icon: Icons.calendar_month,
          color: AppColors.bluePrimary,
          onTap: _goToRecommendation,
        ),
        const SizedBox(height: 14),
        _bigBtn(
          label: 'Llamar a familiar',
          icon: Icons.people,
          color: AppColors.greenConfirm,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CaregiverScreen()),
          ),
        ),
      ],
    );
  }

  Widget _bigBtn({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    Color textColor = Colors.white,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 88,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: textColor, size: 28),
              ),
              const SizedBox(width: 18),
              Text(
                label,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
