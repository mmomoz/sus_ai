import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/models/health_center.dart';
import '../../../core/providers/appointments_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/public/time_slot_chip.dart';
import 'appointment_confirmation_screen.dart';

List<DateTime> _nextDays(int count) {
  final now = DateTime.now();
  return List.generate(count, (i) => now.add(Duration(days: i + 1)));
}

class AppointmentCalendarScreen extends ConsumerStatefulWidget {
  final HealthCenter center;
  final String service;

  const AppointmentCalendarScreen({
    super.key,
    required this.center,
    required this.service,
  });

  @override
  ConsumerState<AppointmentCalendarScreen> createState() =>
      _AppointmentCalendarScreenState();
}

class _AppointmentCalendarScreenState
    extends ConsumerState<AppointmentCalendarScreen> {
  final _days = _nextDays(7);
  int _selectedDayIndex = 0;
  String? _selectedTime;

  @override
  Widget build(BuildContext context) {
    final selectedDate = _days[_selectedDayIndex];
    final slotsAsync = ref.watch(
      availableSlotsProvider(
        slotQuery(centerId: widget.center.id, date: selectedDate),
      ),
    );

    final dayFmt = DateFormat('EEE', 'es');
    final numFmt = DateFormat('d', 'es');
    final fullFmt = DateFormat("EEEE d 'de' MMMM", 'es');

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
          'Seleccionar horario',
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
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: AppColors.bluePrimary.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_hospital,
                              color: AppColors.bluePrimary, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.center.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  widget.service,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.bluePrimary,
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

                    const Text(
                      'Selecciona el día',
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

                    slotsAsync.when(
                      loading: () => const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.bluePrimary)),
                      error: (err, st) => Text(
                        'Error al cargar horarios: $err',
                        style:
                            const TextStyle(color: AppColors.textSecondary),
                      ),
                      data: (times) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Horarios disponibles',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.greenLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${times.length} libres',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.greenConfirm,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (times.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: AppColors.backgroundSecondary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.event_busy,
                                      color: AppColors.textSecondary),
                                  SizedBox(width: 10),
                                  Text(
                                    'Sin horarios disponibles para este día',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: times.map((t) {
                                return TimeSlotChip(
                                  time: t,
                                  selected: _selectedTime == t,
                                  onTap: () =>
                                      setState(() => _selectedTime = t),
                                );
                              }).toList(),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundSecondary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule,
                              color: AppColors.textSecondary, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Horario del centro: ${widget.center.schedule.isNotEmpty ? widget.center.schedule : '08:00 - 16:00'}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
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
            Padding(
              padding: const EdgeInsets.all(24),
              child: GestureDetector(
                onTap: _selectedTime != null
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AppointmentConfirmationScreen(
                              center: widget.center,
                              service: widget.service,
                              date: fullFmt.format(selectedDate),
                              time: _selectedTime!,
                              dateTime: selectedDate,
                            ),
                          ),
                        )
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    color: _selectedTime != null
                        ? AppColors.bluePrimary
                        : AppColors.borderVisible.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: _selectedTime != null
                        ? [
                            BoxShadow(
                              color:
                                  AppColors.bluePrimary.withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            )
                          ]
                        : [],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle_outline,
                          color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        _selectedTime != null
                            ? 'Confirmar · $_selectedTime'
                            : 'Selecciona un horario',
                        style: const TextStyle(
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
          ],
        ),
      ),
    );
  }
}
