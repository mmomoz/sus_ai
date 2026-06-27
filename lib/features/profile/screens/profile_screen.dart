import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/user_session_provider.dart';
import '../../../core/storage/session_storage.dart';
import '../../../core/storage/user_mode_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/public/detail_row.dart';
import '../../../shared/widgets/public/primary_button.dart';
import '../../auth/screens/welcome_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userSessionProvider);

    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.backgroundWarm,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline,
                    size: 72, color: AppColors.textSecondary),
                const SizedBox(height: 20),
                const Text(
                  'Sesión no activa',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ingrese con su Carnet de Identidad para ver su perfil.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                      (route) => false,
                    ),
                    icon: const Icon(Icons.login),
                    label: const Text('Ingresar con CI'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.bluePrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      textStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final initial = user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'U';
    final birthFormatted =
        '${user.birthDate.day.toString().padLeft(2, '0')}/'
        '${user.birthDate.month.toString().padLeft(2, '0')}/'
        '${user.birthDate.year}';

    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Mi perfil',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF005A9C), Color(0xFF0284C7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.bluePrimary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.2),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.6),
                            width: 2),
                      ),
                      child: Center(
                        child: Text(
                          initial,
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'CI: ${user.ci}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'Afiliado SUS verificado',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              const _Section(title: 'Datos personales'),
              const SizedBox(height: 10),
              _InfoCard(
                children: [
                  DetailRow(icon: Icons.person, label: 'Nombre', value: user.fullName),
                  const DetailDivider(),
                  DetailRow(icon: Icons.badge, label: 'CI', value: user.ci),
                  const DetailDivider(),
                  DetailRow(icon: Icons.cake, label: 'Nacimiento', value: birthFormatted),
                  const DetailDivider(),
                  DetailRow(icon: Icons.phone, label: 'Teléfono', value: user.phone),
                  const DetailDivider(),
                  DetailRow(icon: Icons.wc, label: 'Sexo', value: user.gender),
                  const DetailDivider(),
                  DetailRow(icon: Icons.location_city, label: 'Municipio', value: user.municipality),
                  if (user.zone != null) ...[
                    const DetailDivider(),
                    DetailRow(icon: Icons.place, label: 'Zona', value: user.zone!),
                  ],
                ],
              ),
              const SizedBox(height: 20),

              if (user.preferredCenter != null) ...[
                const _Section(title: 'Centro asignado'),
                const SizedBox(height: 10),
                _InfoCard(
                  children: [
                    DetailRow(
                      icon: Icons.local_hospital,
                      label: 'Centro',
                      value: user.preferredCenter!,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],

              if (user.chronicDiseases.isNotEmpty) ...[
                const _Section(title: 'Enfermedades crónicas'),
                const SizedBox(height: 10),
                _InfoCard(
                  children: user.chronicDiseases
                      .map((d) => DetailRow(
                            icon: Icons.monitor_heart,
                            label: '',
                            value: d,
                          ))
                      .toList(),
                ),
                const SizedBox(height: 20),
              ],

              if (user.emergencyContact != null &&
                  user.emergencyContact!.isNotEmpty) ...[
                const _Section(title: 'Contacto de emergencia'),
                const SizedBox(height: 10),
                _InfoCard(
                  children: [
                    DetailRow(
                      icon: Icons.person_pin,
                      label: 'Contacto',
                      value: user.emergencyContact!,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],

              const _Section(title: 'Configuración'),
              const SizedBox(height: 10),
              _SettingItem(
                icon: Icons.notifications_outlined,
                label: 'Notificaciones de citas',
                onTap: () {},
              ),
              const SizedBox(height: 8),
              _SettingItem(
                icon: Icons.language,
                label: 'Idioma',
                trailing: 'Español',
                onTap: () {},
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                label: 'Cambiar modo de usuario',
                icon: Icons.swap_horiz,
                onTap: () async {
                  ref.read(userSessionProvider.notifier).clearUser();
                  await UserModeStorage.clear();
                  await SessionStorage.clear();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                    (route) => false,
                  );
                },
                outlined: true,
                height: 52,
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () async {
                  ref.read(userSessionProvider.notifier).clearUser();
                  await UserModeStorage.clear();
                  await SessionStorage.clear();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                    (route) => false,
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.redLight,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: AppColors.redEmergency.withValues(alpha: 0.3),
                        width: 1.5),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout, color: AppColors.redEmergency, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Cerrar sesión',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.redEmergency,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section({required this.title});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback onTap;

  const _SettingItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.bluePrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_forward_ios,
                size: 14, color: AppColors.borderVisible),
          ],
        ),
      ),
    );
  }
}
