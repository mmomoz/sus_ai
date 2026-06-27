import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/storage/user_mode_storage.dart';
import '../../../shared/widgets/accessibility/accessible_header.dart';
import '../../../shared/widgets/accessibility/accessible_text_size_control.dart';
import '../../mode/screens/role_selector_screen.dart';

class AccessibilitySettingsScreen extends StatefulWidget {
  const AccessibilitySettingsScreen({super.key});

  @override
  State<AccessibilitySettingsScreen> createState() =>
      _AccessibilitySettingsScreenState();
}

class _AccessibilitySettingsScreenState
    extends State<AccessibilitySettingsScreen> {
  TextSizeLevel _textSize = TextSizeLevel.large;
  bool _autoRead = true;
  bool _highContrast = false;
  bool _vibration = true;
  bool _rememberMode = true;
  final _tts = TtsService();

  void _save() {
    _tts.setEnabled(_autoRead);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Configuración guardada'),
        backgroundColor: AppColors.greenConfirm,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _changeMode() async {
    await UserModeStorage.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const RoleSelectorScreen()),
      (r) => false,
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Configuración\nde accesibilidad',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Tamaño de texto
                    _sectionTitle('Tamaño de texto'),
                    const SizedBox(height: 12),
                    AccessibleTextSizeControl(
                      current: _textSize,
                      onChanged: (v) => setState(() => _textSize = v),
                    ),
                    const SizedBox(height: 24),

                    // Opciones con switch
                    _switchCard(
                      icon: Icons.volume_up,
                      iconColor: AppColors.yellowVoice,
                      title: 'Lectura automática',
                      subtitle: 'La app lee las pantallas en voz alta',
                      value: _autoRead,
                      onChanged: (v) => setState(() => _autoRead = v),
                    ),
                    const SizedBox(height: 14),
                    _switchCard(
                      icon: Icons.contrast,
                      iconColor: AppColors.textPrimary,
                      title: 'Alto contraste',
                      subtitle: 'Colores más intensos para mejor visibilidad',
                      value: _highContrast,
                      onChanged: (v) => setState(() => _highContrast = v),
                    ),
                    const SizedBox(height: 14),
                    _switchCard(
                      icon: Icons.vibration,
                      iconColor: AppColors.bluePrimary,
                      title: 'Vibración',
                      subtitle: 'Vibra al confirmar acciones importantes',
                      value: _vibration,
                      onChanged: (v) => setState(() => _vibration = v),
                    ),
                    const SizedBox(height: 14),
                    _switchCard(
                      icon: Icons.accessibility_new,
                      iconColor: AppColors.yellowVoice,
                      title: 'Recordar modo accesible',
                      subtitle: 'Entrar siempre en modo accesible al abrir',
                      value: _rememberMode,
                      onChanged: (v) => setState(() => _rememberMode = v),
                    ),
                    const SizedBox(height: 28),

                    // Guardar
                    GestureDetector(
                      onTap: _save,
                      child: Container(
                        width: double.infinity,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.greenConfirm,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.greenConfirm.withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.save, color: Colors.white, size: 28),
                            SizedBox(width: 12),
                            Text(
                              'Guardar configuración',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Cambiar modo de uso
                    GestureDetector(
                      onTap: _changeMode,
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
                            Icon(Icons.swap_horiz, color: AppColors.bluePrimary, size: 26),
                            SizedBox(width: 12),
                            Text(
                              'Cambiar modo de uso',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.bluePrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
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

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _switchCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 1.2,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppColors.bluePrimary,
              activeTrackColor: AppColors.bluePrimary.withValues(alpha: 0.3),
            ),
          ),
        ],
      ),
    );
  }
}
