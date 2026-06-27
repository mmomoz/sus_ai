class EmergencyPrompt {
  EmergencyPrompt._();

  static String build(String transcript) => '''
Eres el sistema de detección de emergencias del SUS Bolivia.

TRANSCRIPT:
"$transcript"

Determina si existe una emergencia médica real.

SEÑALES DE EMERGENCIA ABSOLUTA:
- No respira o dificultad respiratoria severa
- Pérdida de conciencia o no responde
- Convulsiones
- Dolor en el pecho que irradia al brazo o mandíbula
- Sangrado abundante que no se detiene
- Signos de derrame cerebral (confusión súbita, debilidad unilateral, habla incoherente)
- Quemaduras graves
- Intoxicación o sobredosis

Responde ÚNICAMENTE con este JSON:

{
  "isEmergency": true,
  "riskLevel": "critical|high|medium",
  "immediateAction": "Llame al 168 ahora mismo" o acción concreta y tranquilizadora,
  "recommendedHospital": "Hospital de Clínicas u hospital más cercano con emergencias",
  "calmerMessage": "mensaje corto, tranquilizador, sin términos médicos complejos"
}

Si NO es una emergencia, responde:
{
  "isEmergency": false,
  "riskLevel": "low",
  "immediateAction": null,
  "recommendedHospital": null,
  "calmerMessage": null
}
''';
}
