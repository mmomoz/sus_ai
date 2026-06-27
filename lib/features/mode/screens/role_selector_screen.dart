import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/storage/user_mode_storage.dart';
import '../../../shared/widgets/common/app_logo.dart';
import '../../accessible/screens/accessible_welcome_screen.dart';
import '../../public/screens/public_home_screen.dart';

class RoleSelectorScreen extends StatelessWidget {
  const RoleSelectorScreen({super.key});

  Future<void> _selectMode(BuildContext context, UserMode mode) async {
    await UserModeStorage.save(mode);
    if (!context.mounted) return;
    if (mode == UserMode.accessible) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AccessibleWelcomeScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PublicHomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(child: AppLogo(size: 40)),
                  const SizedBox(width: 12),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.health_and_safety,
                      size: 40,
                      color: AppColors.bluePrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Título
              const Text(
                '¿Cómo desea usar\nla app?',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Puede cambiar esta opción más adelante en Perfil.',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 28),

              // Card: Público general
              _ModeCard(
                title: 'Público general',
                description: 'Buscador, centros, citas y perfil.',
                icon: Icons.person_outline,
                iconBg: const Color(0xFFEFF6FF),
                iconColor: AppColors.bluePrimary,
                features: const ['Buscar servicios', 'Agendar citas', 'Mi perfil'],
                featureIcons: const [Icons.search, Icons.calendar_month, Icons.account_circle],
                buttonLabel: 'Entrar al modo normal',
                buttonColor: AppColors.bluePrimary,
                buttonTextColor: Colors.white,
                onTap: () => _selectMode(context, UserMode.general),
              ),
              const SizedBox(height: 18),

              // Card: Modo accesible
              _ModeCard(
                title: 'Modo accesible',
                description: 'Botones grandes, voz y ayuda familiar.',
                icon: Icons.mic,
                iconBg: const Color(0xFFFFF8DC),
                iconColor: AppColors.yellowVoice,
                features: const ['Texto grande', 'Navegación por voz', 'Ayuda familiar'],
                featureIcons: const [Icons.text_fields, Icons.record_voice_over, Icons.people],
                buttonLabel: 'Usar modo accesible',
                buttonColor: AppColors.yellowVoice,
                buttonTextColor: AppColors.textPrimary,
                onTap: () => _selectMode(context, UserMode.accessible),
                accentColor: AppColors.yellowVoice,
              ),
              const SizedBox(height: 20),

              // Info banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFBFDBFE), width: 1.5),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.bluePrimary, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Puede cambiar el modo cuando lo necesite',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Desde Perfil, puede cambiar entre los modos en cualquier momento.',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Footer
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.favorite, color: AppColors.bluePrimary, size: 20),
                    SizedBox(height: 4),
                    Text(
                      'Su salud, nuestro compromiso',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'SUS Bolivia',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final List<String> features;
  final List<IconData> featureIcons;
  final String buttonLabel;
  final Color buttonColor;
  final Color buttonTextColor;
  final VoidCallback onTap;
  final Color? accentColor;

  const _ModeCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.features,
    required this.featureIcons,
    required this.buttonLabel,
    required this.buttonColor,
    required this.buttonTextColor,
    required this.onTap,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: accentColor != null
              ? accentColor!.withValues(alpha: 0.4)
              : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header de la card
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                  child: Icon(icon, color: iconColor, size: 34),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: iconColor, size: 28),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 16),

            // Features + botón
            Row(
              children: [
                // Features
                Expanded(
                  child: Column(
                    children: List.generate(features.length, (i) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(featureIcons[i], color: iconColor, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              features[i],
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                // Botón
                Flexible(
                  child: GestureDetector(
                    onTap: onTap,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 100, maxWidth: 150),
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                      decoration: BoxDecoration(
                        color: buttonColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: buttonColor.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ],
                      ),
                      child: Text(
                        buttonLabel,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: buttonTextColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
