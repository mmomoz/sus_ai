import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/health_center.dart';
import '../../../core/providers/centers_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/public/search_input.dart';
import '../../../shared/widgets/public/health_center_card.dart';
import '../../../shared/widgets/public/warning_card.dart';
import 'service_selection_screen.dart';

class HealthCenterSelectionScreen extends ConsumerStatefulWidget {
  final String? preselectedService;

  const HealthCenterSelectionScreen({super.key, this.preselectedService});

  @override
  ConsumerState<HealthCenterSelectionScreen> createState() =>
      _HealthCenterSelectionScreenState();
}

class _HealthCenterSelectionScreenState
    extends ConsumerState<HealthCenterSelectionScreen> {
  String _query = '';
  String _selectedFilter = 'Todos';

  static const List<String> _filters = [
    'Todos',
    'Centro de salud',
    'Hospital',
    'Policlínico',
  ];

  List<HealthCenter> _filtered(List<HealthCenter> all) {
    return all.where((c) {
      final matchesQuery = _query.isEmpty ||
          c.name.toLowerCase().contains(_query.toLowerCase()) ||
          c.zone.toLowerCase().contains(_query.toLowerCase());
      final matchesFilter =
          _selectedFilter == 'Todos' || c.type == _selectedFilter;
      final matchesService = widget.preselectedService == null ||
          c.services.contains(widget.preselectedService);
      return matchesQuery && matchesFilter && matchesService;
    }).toList();
  }

  void _goToCenter(HealthCenter c) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceSelectionScreen(center: c),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final centersAsync = ref.watch(allCentersProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios,
                    color: AppColors.textPrimary),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: const Text(
          'Centros de salud',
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  SearchInput(
                    hint: 'Buscar por nombre o zona...',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, i) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final f = _filters[i];
                        final active = _selectedFilter == f;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedFilter = f),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.bluePrimary
                                  : AppColors.cardWhite,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: active
                                    ? AppColors.bluePrimary
                                    : const Color(0xFFE2E8F0),
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              f,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: active
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (widget.preselectedService != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: WarningCard(
                        message:
                            'Buscando centros con: ${widget.preselectedService}',
                        icon: Icons.filter_list,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: centersAsync.when(
                loading: () => const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.bluePrimary)),
                error: (err, st) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off,
                          size: 48, color: AppColors.borderVisible),
                      const SizedBox(height: 12),
                      Text(
                        'Error al cargar centros\n$err',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                data: (all) {
                  final centers = _filtered(all);
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on,
                                size: 16, color: AppColors.bluePrimary),
                            const SizedBox(width: 4),
                            Text(
                              '${centers.length} centros encontrados',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: centers.isEmpty
                            ? const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.search_off,
                                        size: 56,
                                        color: AppColors.borderVisible),
                                    SizedBox(height: 12),
                                    Text(
                                      'No se encontraron centros',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 4),
                                itemCount: centers.length,
                                separatorBuilder: (_, i) =>
                                    const SizedBox(height: 14),
                                itemBuilder: (ctx, i) {
                                  final c = centers[i];
                                  return HealthCenterCard(
                                    center: c,
                                    isNearest: i == 0 && _query.isEmpty,
                                    onBook: () => _goToCenter(c),
                                    onDetail: () => _goToCenter(c),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
