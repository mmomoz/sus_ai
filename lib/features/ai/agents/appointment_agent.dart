import '../../../core/utils/app_logger.dart';
import '../domain/usecases/recommend_service.dart';
import '../services/gemini_service.dart';

/// AppointmentAgent: recommends a specialty, finds available centers,
/// and prepares appointment data. Works alongside CentersAgent for
/// location-aware recommendations.
class AppointmentAgent {
  final RecommendService _recommendService;
  final GeminiService _gemini;

  AppointmentAgent({
    required this._recommendService,
    required this._gemini,
  });

  Future<AppointmentRecommendation> recommend({
    required String symptoms,
    required String municipality,
    required bool isAdultMayor,
    List<String> availableServices = const [],
  }) async {
    AppLogger.agent('Appointment', 'Recommending service for: $municipality');

    final result = await _recommendService.call(
      RecommendServiceParams(
        symptoms: symptoms,
        municipality: municipality,
        isAdultMayor: isAdultMayor,
        availableServices: availableServices,
      ),
    );

    return result.fold(
      (failure) {
        AppLogger.e('AppointmentAgent failed', failure.message);
        return const AppointmentRecommendation(
          recommendedService: 'Medicina General',
          centerType: 'Centro de salud',
          urgency: 'programada',
          explanation: 'Por favor consulte en su centro de salud más cercano.',
        );
      },
      (json) => AppointmentRecommendation(
        recommendedService: json['recommendedService'] as String? ?? 'Medicina General',
        centerType: json['centerType'] as String? ?? 'Centro de salud',
        urgency: json['urgency'] as String? ?? 'programada',
        explanation: json['explanation'] as String? ?? '',
        alternativeService: json['alternativeService'] as String?,
        preventionTip: json['preventionTip'] as String?,
      ),
    );
  }

  Future<Map<String, dynamic>> generateTicketSummary({
    required String centerName,
    required String service,
    required String date,
    required String time,
    required String address,
    required String patientName,
  }) =>
      _gemini.summarizeAppointment(
        centerName: centerName,
        service: service,
        date: date,
        time: time,
        address: address,
        patientName: patientName,
      );
}

class AppointmentRecommendation {
  final String recommendedService;
  final String centerType;
  final String urgency;
  final String explanation;
  final String? alternativeService;
  final String? preventionTip;

  const AppointmentRecommendation({
    required this.recommendedService,
    required this.centerType,
    required this.urgency,
    required this.explanation,
    this.alternativeService,
    this.preventionTip,
  });
}
