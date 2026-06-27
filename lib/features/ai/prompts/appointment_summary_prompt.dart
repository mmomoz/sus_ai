class AppointmentSummaryPrompt {
  AppointmentSummaryPrompt._();

  static String build({
    required String centerName,
    required String service,
    required String date,
    required String time,
    required String address,
    required String patientName,
  }) =>
      '''
Genera un resumen de cita médica para el paciente $patientName del SUS Bolivia.

DATOS DE LA CITA:
- Centro: $centerName
- Servicio: $service
- Fecha: $date
- Hora: $time
- Dirección: $address

Responde con dos versiones:

1. TEXTO_PANTALLA: Resumen claro para mostrar en la app (máximo 4 líneas, use • para viñetas)
2. TEXTO_VOZ: Versión para leer en voz alta (natural, como si una persona lo dijera en español boliviano)
3. MENSAJE_WHATSAPP: Mensaje para enviar al acompañante (incluye todos los datos, emoji ✅)

Responde ÚNICAMENTE con este JSON:
{
  "textoPantalla": "...",
  "textoVoz": "...",
  "mensajeWhatsApp": "..."
}
''';
}
