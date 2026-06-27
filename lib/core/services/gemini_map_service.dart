import '../../features/medical_map/domain/entities/map_filter_entity.dart';

/// Result of Gemini voice/text classification for the medical map.
class GeminiMapResult {
  final String detectedService;
  final bool isEmergency;
  final MapFilterEntity filter;
  final String explanation;

  const GeminiMapResult({
    required this.detectedService,
    required this.isEmergency,
    required this.filter,
    required this.explanation,
  });
}

/// Service that translates natural-language user input into a MapFilterEntity.
///
/// Currently uses keyword matching. Replace [_callGeminiApi] with a real
/// Gemini API call using the key in maps_config.dart when ready.
class GeminiMapService {
  static final GeminiMapService _instance = GeminiMapService._();
  GeminiMapService._();
  factory GeminiMapService() => _instance;

  static const _emergencyKeywords = [
    'emergencia', 'urgente', 'urgencia', 'accidente', 'desmayo',
    'infarto', 'convulsión', 'convulsion', 'grave', 'crítico',
    'sangrado', 'fractura', 'quemadura',
  ];

  static const _serviceKeywords = {
    'Medicina General': ['médico', 'medico', 'consulta', 'general', 'doctor', 'fiebre', 'gripe', 'resfrio', 'dolor'],
    'Pediatría': ['niño', 'nino', 'bebé', 'bebe', 'infantil', 'pediatra', 'hijo'],
    'Odontología': ['diente', 'muela', 'odontología', 'odontologia', 'dental', 'dentista'],
    'Vacunación': ['vacuna', 'vacunación', 'vacunacion', 'vacunar', 'inmunización'],
    'Control Prenatal': ['embarazo', 'embarazada', 'prenatal', 'gestación', 'gestante', 'obstetric'],
    'Planificación Familiar': ['planificación', 'planificacion', 'familiar', 'método', 'anticonceptivo'],
    'Laboratorio': ['análisis', 'analisis', 'examen', 'sangre', 'laboratorio', 'prueba'],
    'Farmacia': ['medicamento', 'medicina', 'farmacia', 'pastilla', 'receta'],
    'Fisioterapia': ['fisioterapia', 'rehabilitación', 'rehabilitacion', 'terapia física', 'fisica'],
    'Psicología': ['psicología', 'psicologia', 'psicólogo', 'psicologo', 'mental', 'ansiedad', 'depresión'],
    'Nutrición': ['nutrición', 'nutricion', 'nutricionista', 'dieta', 'peso'],
    'Cardiología': ['corazón', 'corazon', 'cardiología', 'cardiologia', 'cardíaco', 'cardiaco'],
    'Dermatología': ['piel', 'dermatología', 'dermatologia', 'alergia', 'sarpullido'],
    'Emergencias': ['emergencia', 'urgente', 'urgencia'],
  };

  /// Classifies [text] into a [GeminiMapResult].
  /// Swap _classifyLocally for a real Gemini API call (see maps_config.dart).
  Future<GeminiMapResult> classify(String text) async {
    return _classifyLocally(text);
  }

  GeminiMapResult _classifyLocally(String text) {
    final lower = text.toLowerCase();

    final isEmergency =
        _emergencyKeywords.any((k) => lower.contains(k));

    String detectedService = 'Medicina General';
    for (final entry in _serviceKeywords.entries) {
      if (entry.value.any((k) => lower.contains(k))) {
        detectedService = entry.key;
        break;
      }
    }
    if (isEmergency) detectedService = 'Emergencias';

    final filter = MapFilterEntity(
      selectedServices: [detectedService],
      onlyEmergency: isEmergency,
      onlyOpen: true,
      sortBy: MapSortBy.distance,
    );

    return GeminiMapResult(
      detectedService: detectedService,
      isEmergency: isEmergency,
      filter: filter,
      explanation: isEmergency
          ? 'Se detectó una emergencia. Mostrando hospitales con servicio de urgencias.'
          : 'Mostrando centros con servicio de $detectedService.',
    );
  }

}
