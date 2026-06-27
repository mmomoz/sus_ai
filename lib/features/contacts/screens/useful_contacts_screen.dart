import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class UsefulContactsScreen extends StatelessWidget {
  const UsefulContactsScreen({super.key});

  static const List<Map<String, dynamic>> _contacts = [
    {
      'category': 'Emergencias',
      'items': [
        {
          'name': 'Emergencias SUS',
          'number': '168',
          'description': 'Línea gratuita 24h',
          'icon': Icons.emergency,
          'color': 0xFFD32F2F,
          'bg': 0xFFFFEBEE,
        },
        {
          'name': 'Policía Nacional',
          'number': '110',
          'description': 'Emergencias policiales',
          'icon': Icons.local_police,
          'color': 0xFF005A9C,
          'bg': 0xFFEFF6FF,
        },
        {
          'name': 'Bomberos',
          'number': '119',
          'description': 'Cuerpo de Bomberos',
          'icon': Icons.local_fire_department,
          'color': 0xFFF97316,
          'bg': 0xFFFFF3E0,
        },
      ],
    },
    {
      'category': 'Ministerio de Salud',
      'items': [
        {
          'name': 'Ministerio de Salud',
          'number': '800-10-1019',
          'description': 'Línea gratuita de información',
          'icon': Icons.account_balance,
          'color': 0xFF047857,
          'bg': 0xFFD1FAE5,
        },
        {
          'name': 'SEDES La Paz',
          'number': '2-2204444',
          'description': 'Servicio Departamental de Salud',
          'icon': Icons.business,
          'color': 0xFF005A9C,
          'bg': 0xFFEFF6FF,
        },
      ],
    },
    {
      'category': 'Hospitales de referencia',
      'items': [
        {
          'name': 'Hospital de Clínicas',
          'number': '2-456-7000',
          'description': 'Av. Saavedra s/n, Miraflores · 24h',
          'icon': Icons.local_hospital,
          'color': 0xFF005A9C,
          'bg': 0xFFEFF6FF,
        },
        {
          'name': 'Hospital del Niño',
          'number': '2-222-0210',
          'description': 'Miraflores · Pediatría',
          'icon': Icons.child_care,
          'color': 0xFF047857,
          'bg': 0xFFD1FAE5,
        },
        {
          'name': 'Hospital de la Mujer',
          'number': '2-249-0025',
          'description': 'Sopocachi · Ginecología y Obstetricia',
          'icon': Icons.pregnant_woman,
          'color': 0xFF9333EA,
          'bg': 0xFFF5F3FF,
        },
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Contactos útiles',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            const SizedBox(height: 8),

            // Buscador rápido de número
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF005A9C), Color(0xFF0284C7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text(
                    'Emergencia médica',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Llamando al 168...'),
                          backgroundColor: AppColors.redEmergency,
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.phone,
                              color: AppColors.redEmergency, size: 24),
                          SizedBox(width: 8),
                          Text(
                            'Llamar al 168',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: AppColors.redEmergency,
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

            ..._contacts.map((category) {
              final name = category['category'] as String;
              final items =
                  category['items'] as List<Map<String, dynamic>>;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ContactCard(item: item),
                      )),
                  const SizedBox(height: 14),
                ],
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final Map<String, dynamic> item;

  const _ContactCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final color = Color(item['color'] as int);
    final bg = Color(item['bg'] as int);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(item['icon'] as IconData, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] as String,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  item['description'] as String,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text('Llamando al ${item['number']}...'),
                  backgroundColor: color,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: color.withValues(alpha: 0.4), width: 1),
              ),
              child: Row(
                children: [
                  Icon(Icons.phone, size: 14, color: color),
                  const SizedBox(width: 4),
                  Text(
                    item['number'] as String,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
