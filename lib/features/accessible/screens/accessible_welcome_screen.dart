import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/storage/user_mode_storage.dart';
import '../../../shared/widgets/accessibility/accessible_header.dart';
import '../../../shared/widgets/accessibility/accessible_big_button.dart';
import '../../../shared/widgets/accessibility/accessible_text_size_control.dart';
import '../../mode/screens/role_selector_screen.dart';
import 'accessible_identification_screen.dart';
import 'voice_reason_screen.dart';
import 'accessible_emergency_screen.dart';
import 'caregiver_screen.dart';

class AccessibleWelcomeScreen extends StatefulWidget {
  const AccessibleWelcomeScreen({super.key});

  @override
  State<AccessibleWelcomeScreen> createState() => _AccessibleWelcomeScreenState();
}

class _AccessibleWelcomeScreenState extends State<AccessibleWelcomeScreen> {
  TextSizeLevel _textSize = TextSizeLevel.large;
  final _tts = TtsService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tts.speak(
        'Bienvenido al SUS. Toque una opción grande en la pantalla o diga lo que necesita.',
        context: context,
      );
    });
  }

  void _goToVoice() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const VoiceReasonScreen()),
    );
  }

  void _goToAppointment() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AccessibleIdentificationScreen()),
    );
  }

  void _goToEmergency() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AccessibleEmergencyScreen()),
    );
  }

  void _goToCaregiver() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CaregiverScreen()),
    );
  }

  void _changeMode() async {
    await UserModeStorage.clear();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RoleSelectorScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      body: SafeArea(
        child: Column(
          children: [
            AccessibleHeader(onModeChange: _changeMode),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bienvenido,\n¿cómo desea continuar?',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Botón: Hablar
                    Semantics(
                      button: true,
                      label: 'Hablar, diga qué necesita',
                      child: GestureDetector(
                        onTap: _goToVoice,
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 110),
                          decoration: BoxDecoration(
                            color: AppColors.yellowVoice,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.yellowVoice.withValues(alpha: 0.35),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              )
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                          child: Row(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.mic, color: AppColors.textPrimary, size: 34),
                              ),
                              const SizedBox(width: 20),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Hablar',
                                    style: TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Diga qué necesita',
                                    style: TextStyle(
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
                    ),
                    const SizedBox(height: 16),

                    // Botón: Quiero una cita
                    AccessibleBigButton(
                      label: 'Quiero una cita',
                      icon: Icons.calendar_month,
                      backgroundColor: AppColors.bluePrimary,
                      textColor: Colors.white,
                      onTap: _goToAppointment,
                    ),
                    const SizedBox(height: 16),

                    // Botón: Es una emergencia
                    AccessibleBigButton(
                      label: 'Es una emergencia',
                      icon: Icons.emergency,
                      backgroundColor: AppColors.redEmergency,
                      textColor: Colors.white,
                      onTap: _goToEmergency,
                    ),
                    const SizedBox(height: 16),

                    // Botón: Llamar a mi familiar
                    AccessibleBigButton(
                      label: 'Llamar a mi familiar',
                      icon: Icons.call,
                      backgroundColor: AppColors.greenConfirm,
                      textColor: Colors.white,
                      onTap: _goToCaregiver,
                    ),
                    const SizedBox(height: 20),

                    // Botón secundario: Escuchar instrucciones
                    GestureDetector(
                      onTap: () => _tts.speak(
                        'Toque Hablar para decir qué necesita. '
                        'Toque Quiero una cita para agendar. '
                        'Toque Emergencia si se siente muy mal.',
                        context: context,
                      ),
                      child: Container(
                        width: double.infinity,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.bluePrimary, width: 2),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.volume_up, color: AppColors.bluePrimary, size: 26),
                            SizedBox(width: 10),
                            Text(
                              'Escuchar instrucciones',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.bluePrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Control de tamaño de texto
                    AccessibleTextSizeControl(
                      current: _textSize,
                      onChanged: (v) => setState(() => _textSize = v),
                    ),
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
