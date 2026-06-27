import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_logger.dart';

/// CaregiverAgent: manages trusted contact interactions.
/// Prepares WhatsApp messages, appointment sharing, and emergency alerts.
class CaregiverAgent {
  CaregiverAgent();

  String buildAppointmentShareMessage({
    required String patientName,
    required String centerName,
    required String service,
    required String date,
    required String time,
    required String address,
    required String caregiverName,
  }) {
    AppLogger.agent('Caregiver', 'Building appointment share message');
    return '''✅ *Cita Médica SUS Bolivia*

Hola $caregiverName, le informamos que $patientName tiene una cita médica:

📋 *Servicio:* $service
🏥 *Centro:* $centerName
📅 *Fecha:* $date
🕐 *Hora:* $time
📍 *Dirección:* $address

Por favor acompáñele o asegúrese de que llegue a tiempo.

_SUS Bolivia - Sistema Único de Salud_''';
  }

  String buildEmergencyMessage({
    required String patientName,
    required String caregiverName,
    required String symptoms,
    String? location,
  }) {
    AppLogger.agent('Caregiver', 'Building emergency message');
    return '''🚨 *EMERGENCIA MÉDICA - SUS Bolivia*

$caregiverName, su familiar *$patientName* necesita ayuda urgente.

⚠️ *Síntomas reportados:* $symptoms
${location != null ? '📍 *Ubicación:* $location\n' : ''}
🆘 *Llame al ${AppConstants.emergencyNumber}* (Emergencias Bolivia)
🚑 *Ambulancia:* ${AppConstants.ambulanceNumber}

Diríjase al hospital más cercano con emergencias.''';
  }

  String buildReminderMessage({
    required String patientName,
    required String centerName,
    required String time,
    required int hoursBeforeAppointment,
  }) =>
      '⏰ Recordatorio: $patientName tiene cita en $centerName '
      'en $hoursBeforeAppointment horas (a las $time). '
      'Por favor prepárese con anticipación.';
}
