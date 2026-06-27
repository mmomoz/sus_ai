import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/user_session_provider.dart';
import '../../../core/storage/session_storage.dart';
import '../../../core/storage/user_mode_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/users/data/models/user_model.dart';
import '../../../shared/widgets/public/primary_button.dart';
import '../../../shared/widgets/public/form_field_card.dart';
import '../../../shared/widgets/public/warning_card.dart';
import '../../accessible/screens/accessible_welcome_screen.dart';
import '../../mode/screens/role_selector_screen.dart';
import '../../public/screens/public_home_screen.dart';
import 'quick_register_screen.dart';

class SusVerificationScreen extends ConsumerStatefulWidget {
  const SusVerificationScreen({super.key});

  @override
  ConsumerState<SusVerificationScreen> createState() =>
      _SusVerificationScreenState();
}

class _SusVerificationScreenState
    extends ConsumerState<SusVerificationScreen> {
  final _ciController = TextEditingController();
  final _birthController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _ciController.dispose();
    _birthController.dispose();
    super.dispose();
  }

  DateTime? _parseBirth(String raw) {
    final parts = raw.split('/');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  Future<void> _verify() async {
    final ci = _ciController.text.trim();
    final birthRaw = _birthController.text.trim();

    if (ci.isEmpty || birthRaw.isEmpty) {
      setState(() => _error = 'Por favor complete ambos campos.');
      return;
    }
    if (ci.length < 6) {
      setState(() => _error = 'El CI debe tener al menos 6 dígitos.');
      return;
    }
    final birthDate = _parseBirth(birthRaw);
    if (birthDate == null) {
      setState(() => _error = 'Fecha inválida. Use el formato DD/MM/AAAA.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final user = await _queryUser(ci: ci, birthDate: birthDate);
      if (!mounted) return;
      if (user != null) {
        ref.read(userSessionProvider.notifier).setUser(user);
        await SessionStorage.save(user.uid);
        if (!mounted) return;
        final mode = await UserModeStorage.load();
        if (!mounted) return;
        Widget destination;
        if (mode == UserMode.accessible) {
          destination = const AccessibleWelcomeScreen();
        } else if (mode == UserMode.general) {
          destination = const PublicHomeScreen();
        } else {
          destination = const RoleSelectorScreen();
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => destination),
        );
      } else {
        setState(() => _error = 'CI no encontrada en el sistema SUS.');
      }
    } catch (e) {
      setState(() => _error = 'Error de conexión. Intente de nuevo.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<UserModel?> _queryUser({
    required String ci,
    required DateTime birthDate,
  }) async {
    final db = FirebaseFirestore.instance;
    final start = DateTime(birthDate.year, birthDate.month, birthDate.day);
    final end = start.add(const Duration(days: 1));
    final snap = await db
        .collection('users')
        .where('ci', isEqualTo: ci)
        .where('birthDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('birthDate', isLessThan: Timestamp.fromDate(end))
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return UserModel.fromFirestore(snap.docs.first);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Verificación SUS',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Icon(
                    Icons.badge,
                    size: 54,
                    color: AppColors.bluePrimary,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Ingresa tus datos',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Verificamos tu identidad con el Carnet de Identidad registrado en el SUS.',
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              FormFieldCard(
                label: 'Número de Carnet de Identidad',
                hint: 'Ej. 12345678',
                controller: _ciController,
                prefixIcon: Icons.badge_outlined,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 16),
              FormFieldCard(
                label: 'Fecha de nacimiento',
                hint: 'DD/MM/AAAA',
                controller: _birthController,
                prefixIcon: Icons.calendar_today_outlined,
                keyboardType: TextInputType.datetime,
              ),
              const SizedBox(height: 20),
              if (_error != null) ...[
                WarningCard.red(message: _error!, icon: Icons.error_outline),
                const SizedBox(height: 12),
                if (_error!.contains('no encontrada'))
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const QuickRegisterScreen()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color:
                                AppColors.bluePrimary.withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.person_add,
                              color: AppColors.bluePrimary, size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '¿Primera vez en el SUS?',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.bluePrimary,
                                  ),
                                ),
                                Text(
                                  'Registro rápido con CI',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios,
                              size: 14, color: AppColors.bluePrimary),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
              ],
              PrimaryButton(
                label: 'Verificar identidad',
                icon: Icons.verified_user,
                onTap: _verify,
                loading: _loading,
                height: 56,
              ),
              const SizedBox(height: 16),
              const WarningCard(
                message:
                    'Tus datos están protegidos bajo la Ley 164 de Telecomunicaciones y Tecnologías de la Información de Bolivia.',
                icon: Icons.security,
              ),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundSecondary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Demo: CI 12345678 · 15/03/1990',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      fontFamily: 'monospace',
                    ),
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
