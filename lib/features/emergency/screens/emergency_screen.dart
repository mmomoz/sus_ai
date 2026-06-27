import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/health_center.dart';
import '../../../core/providers/centers_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/public/detail_row.dart';
import '../../../shared/widgets/public/warning_card.dart';

class EmergencyScreen extends ConsumerWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final centersAsync = ref.watch(emergencyCentersProvider);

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
          'Emergencia',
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
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.redEmergency.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(Icons.emergency, size: 56, color: Colors.white),
                    const SizedBox(height: 12),
                    const Text(
                      'Línea de Emergencias',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Servicio gratuito disponible las 24 horas',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Llamando al 168...'),
                          backgroundColor: AppColors.redEmergency,
                        ),
                      ),
                      child: Container(
                        width: double.infinity,
                        height: 68,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.phone,
                                color: AppColors.redEmergency, size: 30),
                            SizedBox(width: 12),
                            Text(
                              'LLAMAR AL 168',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.redEmergency,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              const WarningCard(
                message:
                    'En caso de emergencia grave, llama al 168 o dirígete al hospital más cercano de inmediato.',
                icon: Icons.warning_amber_rounded,
              ),
              const SizedBox(height: 24),

              const Text(
                'Hospitales de emergencia cercanos',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              centersAsync.when(
                loading: () => const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.redEmergency)),
                error: (err, st) => Text(
                  'Error al cargar centros: $err',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                data: (centers) => centers.isEmpty
                    ? const Text(
                        'No hay hospitales de emergencia registrados.',
                        style: TextStyle(color: AppColors.textSecondary),
                      )
                    : Column(
                        children: centers
                            .map((c) => Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: _HospitalCard(center: c),
                                ))
                            .toList(),
                      ),
              ),

              const SizedBox(height: 24),
              const Text(
                '¿Qué hacer en una emergencia?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ..._tips.map((tip) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _TipCard(
                      number: tip['number']!,
                      text: tip['text']!,
                      icon: tip['icon'] as IconData,
                    ),
                  )),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  static final List<Map<String, dynamic>> _tips = [
    {'number': '1', 'text': 'Mantén la calma y llama al 168.', 'icon': Icons.phone_in_talk},
    {'number': '2', 'text': 'Proporciona tu nombre, ubicación exacta y descripción de la emergencia.', 'icon': Icons.location_on},
    {'number': '3', 'text': 'Si el paciente está inconsciente, no lo muevas a menos que esté en peligro inmediato.', 'icon': Icons.personal_injury},
    {'number': '4', 'text': 'Espera instrucciones del operador hasta que llegue la ayuda.', 'icon': Icons.headset_mic},
  ];
}

class _HospitalCard extends StatelessWidget {
  final HealthCenter center;
  const _HospitalCard({required this.center});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: AppColors.redEmergency.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.redLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.local_hospital,
                    color: AppColors.redEmergency, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      center.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${center.type} · ${center.distanceKm.toStringAsFixed(1)} km',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.redEmergency,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '24h',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          if (center.address.isNotEmpty) ...[
            const DetailDivider(),
            DetailRow(
                icon: Icons.location_on,
                label: 'Dirección',
                value: center.address),
          ],
          const SizedBox(height: 8),
          DetailRow(
              icon: Icons.phone, label: 'Teléfono', value: center.phone),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Llamando a ${center.phone}...'),
                      backgroundColor: AppColors.bluePrimary,
                    ),
                  ),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.bluePrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.phone, color: Colors.white, size: 18),
                        SizedBox(width: 6),
                        Text('Llamar',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(
                          content: Text('Abriendo mapa...'))),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSecondary,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFFE2E8F0), width: 1.5),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.map_outlined,
                            color: AppColors.textSecondary, size: 18),
                        SizedBox(width: 6),
                        Text('Cómo llegar',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final String number;
  final String text;
  final IconData icon;

  const _TipCard({required this.number, required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.redLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.redEmergency,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                )),
          ),
          Icon(icon, size: 20, color: AppColors.redEmergency),
        ],
      ),
    );
  }
}
