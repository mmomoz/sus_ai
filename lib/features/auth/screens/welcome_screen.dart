import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/common/app_logo.dart';
import '../../../shared/widgets/public/primary_button.dart';
import 'sus_verification_screen.dart';
import '../../appointments/screens/health_center_selection_screen.dart';
import '../../emergency/screens/emergency_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const AppLogo(size: 36),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.greenLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.verified_user,
                              size: 14, color: AppColors.greenConfirm),
                          SizedBox(width: 4),
                          Text(
                            'Atención gratuita',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.greenConfirm,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Ilustración médica central
                Center(
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      gradient: const RadialGradient(
                        colors: [
                          Color(0xFFEFF6FF),
                          Color(0xFFDBEAFE),
                        ],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.health_and_safety,
                      size: 90,
                      color: AppColors.bluePrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 36),

                // Título
                const Text(
                  'Agenda tu atención\nen el SUS',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Consulta centros, agenda citas y recibe tu ticket digital de forma rápida y gratuita.',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 40),

                // Botón principal
                Semantics(
                  button: true,
                  label: 'Ingresar con carnet de identidad',
                  child: PrimaryButton(
                    label: 'Ingresar con CI',
                    icon: Icons.badge,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SusVerificationScreen()),
                    ),
                    height: 58,
                  ),
                ),
                const SizedBox(height: 14),

                // Buscar centro (secundario)
                PrimaryButton(
                  label: 'Buscar centro de salud',
                  icon: Icons.local_hospital,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const HealthCenterSelectionScreen()),
                  ),
                  color: AppColors.blueLight,
                  height: 52,
                ),
                const SizedBox(height: 14),

                // Emergencia
                Semantics(
                  button: true,
                  label: 'Emergencia médica',
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const EmergencyScreen()),
                    ),
                    child: Container(
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.redEmergency,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.redEmergency.withValues(alpha: 0.28),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.emergency, color: Colors.white, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Emergencia',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Ayuda
                Center(
                  child: TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.help_outline,
                        size: 18, color: AppColors.textSecondary),
                    label: const Text(
                      'Ayuda',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Footer
                const Center(
                  child: Column(
                    children: [
                      Text(
                        'Su salud, nuestro compromiso',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'SUS Bolivia · Ministerio de Salud',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.borderVisible,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
