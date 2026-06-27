import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/agent_recommendation.dart';
import '../../../core/services/tts_service.dart';
import '../../../shared/widgets/accessibility/accessible_header.dart';
import '../../../shared/widgets/accessibility/accessible_step_indicator.dart';
import '../../../shared/widgets/accessibility/accessible_time_option_card.dart';
import 'accessible_confirmation_screen.dart';

List<Map<String, String>> _buildTimeSlots() {
  final now = DateTime.now();
  final fmt = DateFormat("EEEE d 'de' MMMM", 'es');
  return [
    {'day': fmt.format(now.add(const Duration(days: 1))), 'time': '09:00'},
    {'day': fmt.format(now.add(const Duration(days: 2))), 'time': '10:30'},
    {'day': fmt.format(now.add(const Duration(days: 3))), 'time': '08:30'},
  ];
}

class AccessibleScheduleScreen extends StatefulWidget {
  final AgentRecommendation recommendation;
  const AccessibleScheduleScreen({super.key, required this.recommendation});

  @override
  State<AccessibleScheduleScreen> createState() => _AccessibleScheduleScreenState();
}

class _AccessibleScheduleScreenState extends State<AccessibleScheduleScreen> {
  int? _selectedIndex;
  final _tts = TtsService();
  late final List<Map<String, String>> _slots;

  @override
  void initState() {
    super.initState();
    _slots = _buildTimeSlots();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tts.speak(
        'Elija un horario disponible. Tenemos opciones para los próximos días.',
        context: context,
      );
    });
  }

  void _confirm() {
    if (_selectedIndex == null) return;
    final slot = _slots[_selectedIndex!];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AccessibleConfirmationScreen(
          recommendation: widget.recommendation,
          selectedDate: slot['day']!,
          selectedTime: slot['time']!,
        ),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AccessibleStepIndicator(total: 5, current: 3),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Elija un horario',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.recommendation.service,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ...List.generate(_slots.length, (i) {
                      final slot = _slots[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: AccessibleTimeOptionCard(
                          dayLabel: slot['day']!,
                          time: slot['time']!,
                          selected: _selectedIndex == i,
                          onTap: () => setState(() => _selectedIndex = i),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => _tts.speak(
                        'Hay ${_slots.length} horarios disponibles. '
                        'Toque cada opción para seleccionarla.',
                        context: context,
                      ),
                      child: Container(
                        width: double.infinity,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.bluePrimary, width: 2),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.volume_up, color: AppColors.bluePrimary, size: 26),
                            SizedBox(width: 10),
                            Text(
                              'Escuchar opciones',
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
                    const SizedBox(height: 24),
                    if (_selectedIndex != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundSecondary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'Horario seleccionado: ${_slots[_selectedIndex!]['day']} a las ${_slots[_selectedIndex!]['time']}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    GestureDetector(
                      onTap: _selectedIndex != null ? _confirm : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: double.infinity,
                        height: 88,
                        decoration: BoxDecoration(
                          color: _selectedIndex != null
                              ? AppColors.greenConfirm
                              : const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: _selectedIndex != null
                                  ? Colors.white
                                  : const Color(0xFF94A3B8),
                              size: 30,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Confirmar horario',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: _selectedIndex != null
                                    ? Colors.white
                                    : const Color(0xFF94A3B8),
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
}
