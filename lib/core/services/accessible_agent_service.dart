import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../features/centers/data/models/health_center_model.dart';
import '../models/agent_recommendation.dart';
import '../models/health_center.dart';

/// Classifies voice phrases and builds an AgentRecommendation using real
/// Firestore centers. Falls back to a generic center if no match.
class AccessibleAgentService {
  static final AccessibleAgentService _instance =
      AccessibleAgentService._internal();
  factory AccessibleAgentService() => _instance;
  AccessibleAgentService._internal();

  Future<AgentRecommendation?> classify(String phrase) async {
    final lower = phrase.toLowerCase();
    String service;
    String reason;
    bool isEmergency = false;

    if (lower.contains('emergencia') ||
        lower.contains('accidente') ||
        lower.contains('desmay') ||
        lower.contains('infarto')) {
      service = 'Emergencia';
      reason = 'Emergencia médica';
      isEmergency = true;
    } else if (lower.contains('presión') || lower.contains('presion')) {
      service = 'Medicina General';
      reason = 'Control de presión arterial';
    } else if (lower.contains('diabetes') || lower.contains('azúcar') || lower.contains('glucosa')) {
      service = 'Medicina General';
      reason = 'Control de diabetes';
    } else if (lower.contains('muela') || lower.contains('diente') || lower.contains('dental')) {
      service = 'Odontología';
      reason = 'Dolor dental';
    } else if (lower.contains('cabeza') || lower.contains('migraña')) {
      service = 'Medicina General';
      reason = 'Dolor de cabeza / migraña';
    } else if (lower.contains('vacuna') || lower.contains('vacunación')) {
      service = 'Vacunas';
      reason = 'Aplicación de vacuna';
    } else if (lower.contains('niño') || lower.contains('bebe') || lower.contains('hijo')) {
      service = 'Pediatría';
      reason = 'Consulta pediátrica';
    } else {
      service = 'Medicina General';
      reason = 'Consulta médica general';
    }

    final center = await _fetchCenter(service: service, emergency: isEmergency);
    if (center == null) return null;

    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final dateFmt = DateFormat("EEEE d 'de' MMMM", 'es');

    return AgentRecommendation(
      service: service,
      reason: reason,
      center: center,
      date: dateFmt.format(tomorrow),
      time: '09:00',
      isEmergency: isEmergency,
    );
  }

  Future<HealthCenter?> _fetchCenter({
    required String service,
    bool emergency = false,
  }) async {
    try {
      final db = FirebaseFirestore.instance;
      Query<Map<String, dynamic>> q = db.collection('health_centers');

      if (emergency) {
        q = q.where('emergencyAvailable', isEqualTo: true).limit(1);
      } else {
        q = q.where('services', arrayContains: service).limit(1);
      }

      final snap = await q.get();
      if (snap.docs.isNotEmpty) {
        return HealthCenterModel.fromFirestore(snap.docs.first).toHealthCenter();
      }

      // Fallback: any center
      final all = await db.collection('health_centers').limit(1).get();
      if (all.docs.isEmpty) return null;
      return HealthCenterModel.fromFirestore(all.docs.first).toHealthCenter();
    } catch (e) {
      return null;
    }
  }
}
