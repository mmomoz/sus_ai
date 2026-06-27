import '../../../../shared/models/result.dart';
import '../entities/location_entity.dart';
import '../repositories/maps_repository.dart';

class CalculateRouteParams {
  final LocationEntity origin;
  final LocationEntity destination;
  const CalculateRouteParams({required this.origin, required this.destination});
}

class CalculateRoute extends UseCase<RouteEntity, CalculateRouteParams> {
  final MapsRepository _repository;
  CalculateRoute(this._repository);

  @override
  Future<AppResult<RouteEntity>> call(CalculateRouteParams params) =>
      _repository.calculateRoute(
        origin: params.origin,
        destination: params.destination,
      );
}
