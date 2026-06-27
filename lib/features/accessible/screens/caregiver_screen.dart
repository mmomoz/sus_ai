import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/appointment.dart';
import '../../../core/services/tts_service.dart';
import '../../../shared/widgets/accessibility/accessible_header.dart';

class CaregiverScreen extends StatefulWidget {
  final Appointment? appointmentToSend;
  const CaregiverScreen({super.key, this.appointmentToSend});

  @override
  State<CaregiverScreen> createState() => _CaregiverScreenState();
}

class _CaregiverScreenState extends State<CaregiverScreen> {
  final _tts = TtsService();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _relationship = 'Hijo / Hija';
  bool _sendAppointments = true;
  bool _saved = false;

  static const _relationships = [
    'Hijo / Hija',
    'Nieto / Nieta',
    'Esposo / Esposa',
    'Cuidador',
    'Vecino',
    'Otro',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tts.speak(
        'Puede guardar un familiar para enviarle sus citas o llamarlo rápidamente.',
        context: context,
      );
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _saved = true);
    _tts.speak('Acompañante guardado correctamente.', context: context);
  }

  void _sendAppointment() {
    _tts.speak(
      'Enviando cita a ${_nameCtrl.text}. Número: ${_phoneCtrl.text}.',
      context: context,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Cita enviada a ${_nameCtrl.text}'),
        backgroundColor: AppColors.greenConfirm,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¿Quién puede ayudarle?',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.greenLight,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.greenConfirm, width: 1.5),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, color: AppColors.greenConfirm, size: 24),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Puede guardar un familiar para enviarle sus citas o llamarlo rápidamente.',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    if (_saved)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.greenLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.greenConfirm, width: 1.5),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.check_circle, color: AppColors.greenConfirm, size: 24),
                            SizedBox(width: 10),
                            Text(
                              'Acompañante guardado',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.greenConfirm,
                              ),
                            ),
                          ],
                        ),
                      ),

                    _fieldLabel('Nombre del familiar'),
                    const SizedBox(height: 8),
                    _bigField(_nameCtrl, 'Nombre completo', Icons.person),
                    const SizedBox(height: 20),

                    _fieldLabel('Teléfono'),
                    const SizedBox(height: 8),
                    _bigField(_phoneCtrl, '7XXXXXXX', Icons.phone,
                        type: TextInputType.phone),
                    const SizedBox(height: 20),

                    _fieldLabel('Parentesco'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _relationships.map((r) {
                        final sel = _relationship == r;
                        return GestureDetector(
                          onTap: () => setState(() => _relationship = r),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 12),
                            decoration: BoxDecoration(
                              color: sel ? AppColors.bluePrimary : AppColors.cardWhite,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: sel
                                    ? AppColors.bluePrimary
                                    : const Color(0xFFCBD5E1),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              r,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: sel ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            '¿Enviarle mis citas automáticamente?',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Transform.scale(
                          scale: 1.3,
                          child: Switch(
                            value: _sendAppointments,
                            onChanged: (v) => setState(() => _sendAppointments = v),
                            activeThumbColor: AppColors.greenConfirm,
                            activeTrackColor: AppColors.greenLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    _actionBtn(
                      label: 'Guardar acompañante',
                      icon: Icons.save,
                      color: AppColors.bluePrimary,
                      onTap: _save,
                    ),
                    const SizedBox(height: 14),
                    _actionBtn(
                      label: 'Llamar ahora',
                      icon: Icons.call,
                      color: AppColors.greenConfirm,
                      onTap: () => _tts.speak(
                        'Llamando a ${_nameCtrl.text}.',
                        context: context,
                      ),
                    ),
                    if (widget.appointmentToSend != null) ...[
                      const SizedBox(height: 14),
                      _actionBtn(
                        label: 'Enviar mi cita',
                        icon: Icons.send,
                        color: AppColors.greenConfirm,
                        onTap: _sendAppointment,
                      ),
                    ],
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: double.infinity,
                        height: 68,
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_back, color: AppColors.textSecondary, size: 24),
                            SizedBox(width: 10),
                            Text(
                              'Volver',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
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

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _bigField(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    TextInputType type = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 18),
            child: Icon(icon, color: AppColors.bluePrimary, size: 26),
          ),
          Expanded(
            child: TextField(
              controller: ctrl,
              keyboardType: type,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                    fontSize: 18, color: AppColors.borderVisible),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 80,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
