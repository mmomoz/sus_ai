class MedicalTermsPrompt {
  MedicalTermsPrompt._();

  static String build(String term) => '''
Eres un educador de salud del SUS Bolivia.

TÉRMINO MÉDICO: "$term"

Explica este término de forma que lo entienda una persona sin conocimientos médicos en Bolivia.

REGLAS:
- Máximo 2 oraciones.
- Usa analogías cotidianas si es posible.
- Español boliviano simple.
- NO sugieras diagnósticos ni tratamientos.

Responde solo con la explicación, sin formato JSON, sin encabezados.
''';
}
