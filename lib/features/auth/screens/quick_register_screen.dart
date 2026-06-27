import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/public/primary_button.dart';
import '../../../shared/widgets/public/form_field_card.dart';
import '../../../shared/widgets/public/warning_card.dart';
import '../../public/screens/public_home_screen.dart';

class QuickRegisterScreen extends StatefulWidget {
  const QuickRegisterScreen({super.key});

  @override
  State<QuickRegisterScreen> createState() => _QuickRegisterScreenState();
}

class _QuickRegisterScreenState extends State<QuickRegisterScreen> {
  final _nameController = TextEditingController();
  final _ciController = TextEditingController();
  final _birthController = TextEditingController();
  final _phoneController = TextEditingController();
  String _selectedDept = 'La Paz';
  bool _loading = false;
  String? _error;
  int _step = 0;

  static const List<String> _departments = [
    'La Paz', 'Cochabamba', 'Santa Cruz', 'Oruro',
    'Potosí', 'Chuquisaca', 'Tarija', 'Beni', 'Pando',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _ciController.dispose();
    _birthController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final ci = _ciController.text.trim();
    final birth = _birthController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty || ci.isEmpty || birth.isEmpty || phone.isEmpty) {
      setState(() => _error = 'Por favor complete todos los campos.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;
    setState(() => _loading = false);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const PublicHomeScreen()),
      (route) => false,
    );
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
          'Registro rápido',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // Progreso
              Row(
                children: List.generate(2, (i) {
                  return Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: i == 0 ? 6 : 0, left: i == 1 ? 6 : 0),
                      height: 5,
                      decoration: BoxDecoration(
                        color: i <= _step
                            ? AppColors.bluePrimary
                            : const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 6),
              Text(
                'Paso ${_step + 1} de 2',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),

              if (_step == 0) ...[
                const Text(
                  'Datos personales',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Estos datos se verificarán con el padrón del SERECI.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),

                FormFieldCard(
                  label: 'Nombre completo',
                  hint: 'Ej. María Quispe Mamani',
                  controller: _nameController,
                  prefixIcon: Icons.person_outline,
                ),
                const SizedBox(height: 14),
                FormFieldCard(
                  label: 'Número de CI',
                  hint: 'Ej. 12345678',
                  controller: _ciController,
                  prefixIcon: Icons.badge_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: 14),
                FormFieldCard(
                  label: 'Fecha de nacimiento',
                  hint: 'DD/MM/AAAA',
                  controller: _birthController,
                  prefixIcon: Icons.calendar_today_outlined,
                  keyboardType: TextInputType.datetime,
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Continuar',
                  icon: Icons.arrow_forward,
                  onTap: () {
                    if (_nameController.text.trim().isEmpty ||
                        _ciController.text.trim().isEmpty ||
                        _birthController.text.trim().isEmpty) {
                      setState(
                          () => _error = 'Complete todos los campos para continuar.');
                      return;
                    }
                    setState(() {
                      _step = 1;
                      _error = null;
                    });
                  },
                  height: 56,
                ),
              ] else ...[
                const Text(
                  'Contacto y ubicación',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Para asignarte el centro de salud más cercano.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),

                FormFieldCard(
                  label: 'Teléfono / Celular',
                  hint: 'Ej. 70012345',
                  controller: _phoneController,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: 14),

                // Departamento
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Departamento',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: const Color(0xFFE2E8F0), width: 1.5),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedDept,
                          isExpanded: true,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 4),
                          borderRadius: BorderRadius.circular(14),
                          icon: const Icon(Icons.keyboard_arrow_down,
                              color: AppColors.bluePrimary),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                          items: _departments
                              .map((d) => DropdownMenuItem(
                                    value: d,
                                    child: Text(d),
                                  ))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedDept = v ?? _selectedDept),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                if (_error != null) ...[
                  WarningCard.red(
                    message: _error!,
                    icon: Icons.error_outline,
                  ),
                  const SizedBox(height: 16),
                ],

                PrimaryButton(
                  label: 'Crear cuenta y continuar',
                  icon: Icons.check_circle,
                  onTap: _register,
                  loading: _loading,
                  height: 56,
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'Atrás',
                  icon: Icons.arrow_back,
                  onTap: () => setState(() {
                    _step = 0;
                    _error = null;
                  }),
                  outlined: true,
                  height: 48,
                ),
              ],

              if (_step == 0 && _error != null) ...[
                const SizedBox(height: 16),
                WarningCard.red(
                  message: _error!,
                  icon: Icons.error_outline,
                ),
              ],
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
