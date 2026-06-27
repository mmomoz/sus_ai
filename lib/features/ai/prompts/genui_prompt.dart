class GenUIPrompt {
  GenUIPrompt._();

  static String build({
    required int age,
    required bool hasVisionAccessibility,
    required bool hasHearingAccessibility,
    required bool hasWheelchairAccessibility,
    required bool isAdultMayor,
    String? voiceTranscript,
  }) =>
      '''
Eres el motor de adaptación de interfaz del SUS Bolivia.

PERFIL DEL USUARIO:
- Edad: $age años
- Adulto mayor: ${isAdultMayor ? 'Sí' : 'No'}
- Necesita asistencia visual: $hasVisionAccessibility
- Necesita asistencia auditiva: $hasHearingAccessibility
- Usa silla de ruedas: $hasWheelchairAccessibility
${voiceTranscript != null ? '- Usó voz para interactuar: "$voiceTranscript"' : ''}

Determina la configuración óptima de interfaz.

Responde ÚNICAMENTE con este JSON:

{
  "interfaceMode": "accessible|general",
  "textScale": 1.0,
  "enableVoice": true,
  "enableHighContrast": false,
  "primaryButtonSize": "large|medium|standard",
  "animationsReduced": false,
  "speakOnLoad": false,
  "speakOnLoadText": null,
  "reasoning": "justificación breve"
}

REGLAS:
- Si edad >= 60 → interfaceMode: "accessible", textScale >= 1.4
- Si hasVisionAccessibility → textScale >= 1.6, enableHighContrast: true
- Si hasHearingAccessibility → speakOnLoad: false
- Si usó voz → enableVoice: true
''';
}
