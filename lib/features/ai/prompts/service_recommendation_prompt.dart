class ServiceRecommendationPrompt {
  ServiceRecommendationPrompt._();

  static String build({
    required String symptoms,
    required String municipality,
    required bool isAdultMayor,
    List<String> availableServices = const [],
  }) =>
      '''
Eres el asistente de derivación médica del SUS Bolivia.

PERFIL DEL PACIENTE:
- Municipio: $municipality
- Adulto mayor: ${isAdultMayor ? 'Sí' : 'No'}
- Síntomas reportados: "$symptoms"
- Servicios disponibles en su zona: ${availableServices.join(', ')}

Recomienda el servicio médico más adecuado y el tipo de centro.

Responde ÚNICAMENTE con este JSON:

{
  "recommendedService": "Nombre del servicio",
  "centerType": "Centro de salud|Hospital|Clínica",
  "urgency": "inmediata|dentro de 24h|dentro de 72h|programada",
  "explanation": "Explicación simple sin tecnicismos, máximo 3 oraciones",
  "alternativeService": "servicio alternativo si el primero no está disponible",
  "preventionTip": "consejo preventivo relacionado (opcional)"
}
''';
}
