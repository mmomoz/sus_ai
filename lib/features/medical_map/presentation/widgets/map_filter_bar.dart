import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/map_filter_entity.dart';
import '../providers/medical_map_provider.dart';

class MapFilterBar extends ConsumerWidget {
  const MapFilterBar({super.key});

  static const _levels = ['Primer Nivel', 'Segundo Nivel', 'Tercer Nivel'];
  static const _services = [
    'Medicina General', 'Pediatría', 'Odontología', 'Vacunación',
    'Control Prenatal', 'Laboratorio', 'Farmacia', 'Fisioterapia',
    'Psicología', 'Nutrición', 'Emergencias',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(mapFilterProvider);
    final notifier = ref.read(mapFilterProvider.notifier);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Search bar
        Container(
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x18000000), blurRadius: 8, offset: Offset(0, 2))
            ],
          ),
          child: TextField(
            onChanged: notifier.setSearch,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Buscar centro, municipio, servicio…',
              hintStyle:
                  const TextStyle(fontSize: 14, color: AppColors.textSecondary),
              prefixIcon: const Icon(Icons.search,
                  color: AppColors.textSecondary, size: 20),
              suffixIcon: filter.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear,
                          color: AppColors.textSecondary, size: 18),
                      onPressed: () => notifier.setSearch(''),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Quick-filter chips
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              // Reset
              if (filter.hasActiveFilters)
                _QuickChip(
                  label: 'Limpiar',
                  icon: Icons.clear_all,
                  selected: false,
                  color: AppColors.textSecondary,
                  onTap: notifier.reset,
                ),

              _QuickChip(
                label: 'Abierto ahora',
                icon: Icons.schedule,
                selected: filter.onlyOpen,
                onTap: notifier.toggleOpen,
              ),
              _QuickChip(
                label: 'Emergencias',
                icon: Icons.emergency,
                selected: filter.onlyEmergency,
                color: AppColors.redEmergency,
                onTap: notifier.toggleEmergency,
              ),
              _QuickChip(
                label: 'Accesible',
                icon: Icons.accessible,
                selected: filter.onlyWheelchair,
                color: AppColors.greenConfirm,
                onTap: () => notifier.update(
                    filter.copyWith(onlyWheelchair: !filter.onlyWheelchair)),
              ),
              _QuickChip(
                label: 'Con cupos',
                icon: Icons.event_available,
                selected: filter.onlyWithSlots,
                onTap: () => notifier.update(
                    filter.copyWith(onlyWithSlots: !filter.onlyWithSlots)),
              ),

              // Level chips
              const SizedBox(width: 8),
              const _Divider(),
              const SizedBox(width: 8),
              for (final level in _levels)
                _QuickChip(
                  label: level
                      .replaceAll('Nivel', 'N.')
                      .replaceAll('Primer', '1er')
                      .replaceAll('Segundo', '2do')
                      .replaceAll('Tercer', '3er'),
                  selected: filter.selectedLevels.contains(level),
                  onTap: () => notifier.setLevel(level),
                ),

              // Sort
              const SizedBox(width: 8),
              const _Divider(),
              const SizedBox(width: 8),
              _QuickChip(
                label: 'Distancia',
                icon: Icons.near_me,
                selected: filter.sortBy == MapSortBy.distance,
                onTap: () => notifier.setSortBy(MapSortBy.distance),
              ),
              _QuickChip(
                label: 'Calificación',
                icon: Icons.star,
                selected: filter.sortBy == MapSortBy.rating,
                onTap: () => notifier.setSortBy(MapSortBy.rating),
              ),
            ],
          ),
        ),

        // Service chips (only if expanded)
        if (filter.selectedServices.isNotEmpty ||
            filter.hasActiveFilters) ...[
          const SizedBox(height: 4),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final service in _services)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text(service,
                          style: const TextStyle(fontSize: 11)),
                      selected: filter.selectedServices.contains(service),
                      onSelected: (_) => notifier.setService(service),
                      selectedColor: AppColors.bluePrimary.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.bluePrimary,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _QuickChip({
    required this.label,
    this.icon,
    required this.selected,
    this.color = AppColors.bluePrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? color : const Color(0xFFCBD5E1), width: 1),
          boxShadow: selected
              ? null
              : const [
                  BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 4,
                      offset: Offset(0, 1))
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: selected ? Colors.white : color),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 20,
      margin: const EdgeInsets.symmetric(vertical: 7),
      color: const Color(0xFFCBD5E1),
    );
  }
}
