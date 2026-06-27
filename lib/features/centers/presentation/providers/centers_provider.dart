import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/health_center_entity.dart';
import '../../domain/usecases/get_nearby_centers.dart';
import '../../domain/usecases/search_centers.dart';

final nearbyCentersProvider =
    FutureProvider.autoDispose.family<List<HealthCenterEntity>, NearbyCentersParams>(
  (ref, params) async {
    final result = await sl<GetNearbyCenters>().call(
      GetNearbyCentersParams(
        latitude: params.latitude,
        longitude: params.longitude,
        radiusKm: params.radiusKm,
        serviceFilter: params.serviceFilter,
      ),
    );
    return result.fold((_) => [], (centers) => centers);
  },
);

final searchCentersProvider =
    FutureProvider.autoDispose.family<List<HealthCenterEntity>, SearchCentersParams>(
  (ref, params) async {
    final result = await sl<SearchCenters>().call(params);
    return result.fold((_) => [], (centers) => centers);
  },
);

class NearbyCentersParams {
  final double latitude;
  final double longitude;
  final double radiusKm;
  final String? serviceFilter;

  const NearbyCentersParams({
    required this.latitude,
    required this.longitude,
    this.radiusKm = 5.0,
    this.serviceFilter,
  });
}
