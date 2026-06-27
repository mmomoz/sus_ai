import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/appointment.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/public/time_slot_chip.dart';
import '../../../shared/widgets/public/primary_button.dart';
import 'appointment_ticket_screen.dart';

List<DateTime> _nextDays(int count) {
  final now = DateTime.now();
  return List.generate(count, (i) => now.add(Duration(days: i + 1)));
}

class RescheduleAppointmentScreen extends StatefulWidget {
  final Appointment appointment;

  const RescheduleAppointmentScreen({super.key, required this.appointment});

  @override
  State<RescheduleAppointmentScreen> createState() =>
      _RescheduleAppointmentScreenState();
}

class _RescheduleAppointmentScreenState
    extends State<RescheduleAppointmentScreen> {
  final _days = _nextDays(7);
  int _selectedDayIndex = 0;
  String? _selectedTime;
  bool _loading = false;

  static const _times = [
    '08:00', '08:30', '09:00', '09:30', '10:00', '10:30',
    '11:00', '11:30', '14:00', '14:30', '15:00', '15:30',
  ];

  Future<void> _reschedule() async {
    if (_selectedTime == null) return;
    setState(() => _loading = true);
    try {
      final newDate = _days[_selectedDayIndex];
      if (widget.appointment.id.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('appointments')
            .doc(widget.appointment.id)
            .update({
          'date': Timestamp.fromDate(newDate),
          'time': _selectedTime,
          'status': 'rescheduled',
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      if (!mounted) return;
      final fullFmt = DateFormat("EEEE d 'de' MMMM", 'es');
      final newApt = widget.appointment.copyWith(
        date: fullFmt.format(newDate),
        time: _selectedTime!,
        status: AppointmentStatus.rescheduled,
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AppointmentTicketScreen(appointment: newApt),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al reagendar: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dayFmt = DateFormat('EEE', 'es');
    final numFmt = DateFormat('d', 'es');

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
          'Reagendar cita',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color:
                                AppColors.bluePrimary.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.event_repeat,
                              color: AppColors.bluePrimary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.appointment.service,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  widget.appointment.centerName,
                                  style: const TextStyle(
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
                    const SizedBox(height: 24),
                    const Text(
                      'Nueva fecha',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 72,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _days.length,
                        separatorBuilder: (_, i) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final day = _days[i];
                          final selected = _selectedDayIndex == i;
                          return GestureDetector(
                            onTap: () => setState(() {
                              _selectedDayIndex = i;
                              _selectedTime = null;
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: 64,
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.bluePrimary
                                    : AppColors.cardWhite,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.bluePrimary
                                      : const Color(0xFFE2E8F0),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    dayFmt.format(day).toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? Colors.white70
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    numFmt.format(day),
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      color: selected
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Nuevo horario',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _times.map((t) {
                        return TimeSlotChip(
                          time: t,
                          selected: _selectedTime == t,
                          onTap: () => setState(() => _selectedTime = t),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: PrimaryButton(
                label: _selectedTime != null
                    ? 'Confirmar reagendamiento'
                    : 'Selecciona un horario',
                icon: Icons.check_circle,
                onTap: _selectedTime != null ? _reschedule : null,
                loading: _loading,
                height: 56,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
