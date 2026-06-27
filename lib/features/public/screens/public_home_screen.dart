import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/patient.dart';
import '../../../core/providers/appointments_provider.dart';
import '../../../core/providers/centers_provider.dart';
import '../../../core/providers/user_session_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/users/data/models/user_model.dart';
import '../../../shared/widgets/public/public_app_header.dart';
import '../../../shared/widgets/public/search_input.dart';
import '../../../shared/widgets/public/section_title.dart';
import '../../../shared/widgets/public/action_card.dart';
import '../../../shared/widgets/public/appointment_card.dart';
import '../../../shared/widgets/public/health_center_card.dart';
import '../../../shared/widgets/public/public_bottom_nav.dart';
import '../../../shared/widgets/public/warning_card.dart';
import '../../appointments/screens/my_appointments_screen.dart';
import '../../appointments/screens/appointment_ticket_screen.dart';
import '../../appointments/screens/health_center_selection_screen.dart';
import '../../appointments/screens/reschedule_appointment_screen.dart';
import '../../appointments/screens/cancel_appointment_screen.dart';
import '../../emergency/screens/emergency_screen.dart';
import '../../contacts/screens/useful_contacts_screen.dart';
import '../../profile/screens/profile_screen.dart';

Patient _toPatient(UserModel u) => Patient(
      id: u.uid,
      name: u.fullName,
      ci: u.ci,
      birthDate: '${u.birthDate.day}/${u.birthDate.month}/${u.birthDate.year}',
      phone: u.phone,
      municipality: u.municipality,
      zone: u.zone ?? '',
      suggestedCenter: u.preferredCenter ?? 'Centro de Salud',
      emergencyContactName: u.emergencyContact ?? '',
    );

class PublicHomeScreen extends ConsumerStatefulWidget {
  const PublicHomeScreen({super.key});

  @override
  ConsumerState<PublicHomeScreen> createState() => _PublicHomeScreenState();
}

class _PublicHomeScreenState extends ConsumerState<PublicHomeScreen> {
  PublicTab _currentTab = PublicTab.home;

  Widget _buildBody() {
    switch (_currentTab) {
      case PublicTab.home:
        return _HomeTab(onTabChange: (t) => setState(() => _currentTab = t));
      case PublicTab.appointments:
        return const MyAppointmentsScreen();
      case PublicTab.centers:
        return const HealthCenterSelectionScreen();
      case PublicTab.profile:
        return const ProfileScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      body: _buildBody(),
      bottomNavigationBar: PublicBottomNav(
        currentTab: _currentTab,
        onTabChanged: (t) => setState(() => _currentTab = t),
      ),
    );
  }
}

class _HomeTab extends ConsumerWidget {
  final ValueChanged<PublicTab> onTabChange;

  const _HomeTab({required this.onTabChange});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userSessionProvider);
    final centersAsync = ref.watch(allCentersProvider);
    final appointmentsAsync =
        user != null ? ref.watch(patientAppointmentsProvider(user.uid)) : null;

    final upcomingCount = appointmentsAsync?.when(
          data: (list) => list.where((a) => a.isUpcoming).length,
          loading: () => 0,
          error: (err, st) => 0,
        ) ??
        0;

    final nextAppointment = appointmentsAsync?.when(
      data: (list) {
        final upcoming = list.where((a) => a.isUpcoming).toList();
        return upcoming.isNotEmpty ? upcoming.first.toAppointment() : null;
      },
      loading: () => null,
      error: (err, st) => null,
    );

    final nearestCenter = centersAsync.when(
      data: (list) => list.isNotEmpty ? list.first : null,
      loading: () => null,
      error: (err, st) => null,
    );

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (user != null) PublicAppHeader(patient: _toPatient(user)),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SearchInput(
                hint: 'Buscar servicios, centros...',
                readOnly: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HealthCenterSelectionScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SectionTitle(
                title: 'Acciones rápidas',
                action: 'Ver centros',
                onAction: () => onTabChange(PublicTab.centers),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.1,
                children: [
                  ActionCard(
                    title: 'Agendar cita',
                    subtitle: 'Medicina, odonto...',
                    icon: Icons.calendar_month,
                    iconColor: AppColors.bluePrimary,
                    iconBg: const Color(0xFFEFF6FF),
                    onTap: () => onTabChange(PublicTab.centers),
                  ),
                  ActionCard(
                    title: 'Mis citas',
                    subtitle: '$upcomingCount próximas',
                    icon: Icons.event_note,
                    iconColor: AppColors.greenConfirm,
                    iconBg: AppColors.greenLight,
                    onTap: () => onTabChange(PublicTab.appointments),
                    badge: upcomingCount > 0
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.greenConfirm,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$upcomingCount',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : null,
                  ),
                  ActionCard(
                    title: 'Emergencia',
                    subtitle: 'Llamar al 168',
                    icon: Icons.emergency,
                    iconColor: AppColors.redEmergency,
                    iconBg: AppColors.redLight,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const EmergencyScreen()),
                    ),
                  ),
                  ActionCard(
                    title: 'Contactos',
                    subtitle: 'Números útiles',
                    icon: Icons.contacts,
                    iconColor: AppColors.orangeAlert,
                    iconBg: AppColors.orangeLight,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const UsefulContactsScreen()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SectionTitle(
                title: 'Próxima cita',
                action: 'Ver todas',
                onAction: () => onTabChange(PublicTab.appointments),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: nextAppointment != null
                  ? AppointmentCard(
                      appointment: nextAppointment,
                      onViewTicket: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AppointmentTicketScreen(
                              appointment: nextAppointment),
                        ),
                      ),
                      onReschedule: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RescheduleAppointmentScreen(
                              appointment: nextAppointment),
                        ),
                      ),
                      onCancel: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CancelAppointmentScreen(
                              appointment: nextAppointment),
                        ),
                      ),
                    )
                  : const _EmptyAppointment(),
            ),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SectionTitle(
                title: 'Centro más cercano',
                action: 'Ver más',
                onAction: () => onTabChange(PublicTab.centers),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: nearestCenter != null
                  ? HealthCenterCard(
                      center: nearestCenter,
                      isNearest: true,
                      onBook: () => onTabChange(PublicTab.centers),
                      onDetail: () => onTabChange(PublicTab.centers),
                    )
                  : centersAsync.when(
                      data: (_) => const SizedBox.shrink(),
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _x) => const SizedBox.shrink(),
                    ),
            ),
            const SizedBox(height: 20),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: WarningCard(
                message:
                    'Recuerda llevar tu Carnet de Identidad al centro de salud. La atención en el SUS es completamente gratuita.',
                icon: Icons.info_outline,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _EmptyAppointment extends StatelessWidget {
  const _EmptyAppointment();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(Icons.calendar_today, size: 40, color: AppColors.borderVisible),
          SizedBox(height: 10),
          Text(
            'Sin citas próximas',
            style: TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
