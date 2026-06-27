import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/agent_recommendation.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/services/accessible_agent_service.dart';
import '../../../shared/widgets/accessibility/accessible_header.dart';
import '../../../shared/widgets/accessibility/accessible_step_indicator.dart';
import '../../../shared/widgets/accessibility/accessible_audio_button.dart';
import 'accessible_schedule_screen.dart';

class GenuiRecommendationScreen extends StatefulWidget {
  final String voicePhrase;
  final AgentRecommendation? recommendation;

  const GenuiRecommendationScreen({
    super.key,
    required this.voicePhrase,
    required this.recommendation,
  });

  @override
  State<GenuiRecommendationScreen> createState() =>
      _GenuiRecommendationScreenState();
}

class _GenuiRecommendationScreenState extends State<GenuiRecommendationScreen> {
  final _tts = TtsService();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final rec = widget.recommendation;
      if (rec != null) {
        _tts.speak(
          'Le sugiero una cita de ${rec.service} para ${rec.reason} '
          'en ${rec.center.name}, ${rec.date} a las ${rec.time}. '
          '¿Desea confirmar?',
          context: context,
        );
      } else {
        _tts.speak(
          'No entendí bien. ¿Desea una cita con Medicina General?',
          context: context,
        );
      }
    });
  }

  void _confirm(AgentRecommendation rec) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AccessibleScheduleScreen(recommendation: rec),
      ),
    );
  }

  Future<void> _confirmDefault() async {
    setState(() => _loading = true);
    final rec = await AccessibleAgentService().classify('necesito una cita médica');
    if (!mounted) return;
    setState(() => _loading = false);
    if (rec != null) {
      _confirm(rec);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rec = widget.recommendation;
    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      body: SafeArea(
        child: Column(
          children: [
            const AccessibleHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AccessibleStepIndicator(total: 5, current: 3),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: rec != null
                    ? _buildRecommendation(rec)
                    : _buildNotUnderstood(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendation(AgentRecommendation rec) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cita sugerida',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.greenConfirm, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.greenConfirm.withValues(alpha: 0.1),
                blurRadius: 14,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.greenLight,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.greenConfirm, width: 2.5),
                    ),
                    child: const Icon(Icons.check, color: AppColors.greenConfirm, size: 34),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.medical_services,
                                color: AppColors.greenConfirm, size: 20),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                rec.service,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.greenConfirm,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.assignment,
                                color: AppColors.textSecondary, size: 18),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                rec.reason,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(thickness: 1, color: Color(0xFFE2E8F0)),
              const SizedBox(height: 16),
              _dataRow(Icons.location_on, rec.center.name),
              const SizedBox(height: 12),
              _dataRow(Icons.calendar_today, rec.date),
              const SizedBox(height: 12),
              _dataRow(Icons.access_time, rec.time, large: true),
              const SizedBox(height: 16),
              const Text(
                'Esta es la opción recomendada para usted.',
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 16),
              AccessibleAudioButton(
                label: 'Escuchar sugerencia',
                onTap: () => _tts.speak(
                  'Cita de ${rec.service} para ${rec.reason} en ${rec.center.name}, ${rec.date} a las ${rec.time}.',
                  context: context,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: () => _confirm(rec),
          child: Container(
            width: double.infinity,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.greenConfirm,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.greenConfirm.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 32),
                SizedBox(width: 12),
                Text(
                  'Sí, quiero esta cita',
                  style: TextStyle(
                    fontSize: 26,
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
          onTap: () => _confirm(rec),
          child: Container(
            width: double.infinity,
            height: 76,
            decoration: BoxDecoration(
              color: AppColors.bluePrimary,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.access_time, color: Colors.white, size: 28),
                SizedBox(width: 12),
                Text(
                  'Cambiar horario',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () {},
          child: Container(
            width: double.infinity,
            height: 68,
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.bluePrimary, width: 2),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.call, color: AppColors.bluePrimary, size: 26),
                SizedBox(width: 12),
                Text(
                  'Llamar al centro',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.bluePrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotUnderstood() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'No entendí bien',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.backgroundSecondary,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
          ),
          child: const Column(
            children: [
              Icon(Icons.help_outline, color: AppColors.bluePrimary, size: 48),
              SizedBox(height: 12),
              Text(
                '¿Desea una cita con Medicina General?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        GestureDetector(
          onTap: _loading ? null : _confirmDefault,
          child: Container(
            width: double.infinity,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.greenConfirm,
              borderRadius: BorderRadius.circular(22),
            ),
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Colors.white))
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 30),
                      SizedBox(width: 12),
                      Text('Sí',
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.white)),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: double.infinity,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.yellowVoice,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.mic, color: AppColors.textPrimary, size: 28),
                SizedBox(width: 12),
                Text(
                  'Repetir con voz',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _dataRow(IconData icon, String value, {bool large = false}) {
    return Row(
      children: [
        Icon(icon, color: AppColors.bluePrimary, size: 26),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: large ? 34 : 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
