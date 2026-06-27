import axios from "axios";
import { logger } from "../shared/logger";
import { AppError } from "../shared/errors";
import { sanitizeInput } from "../shared/validator";

const GEMINI_API_KEY = process.env.GEMINI_API_KEY ?? "";
const GEMINI_MODEL = process.env.GEMINI_MODEL ?? "gemini-2.0-flash";
const GEMINI_URL = `https://generativelanguage.googleapis.com/v1beta/models/${GEMINI_MODEL}:generateContent`;

interface GeminiResponse {
  candidates?: Array<{
    content?: { parts?: Array<{ text?: string }> };
  }>;
}

async function callGemini(prompt: string): Promise<string> {
  if (!GEMINI_API_KEY) throw new AppError("MISSING_KEY", "Gemini API key no configurada");

  const response = await axios.post<GeminiResponse>(
    GEMINI_URL,
    {
      contents: [{ parts: [{ text: prompt }] }],
      generationConfig: { temperature: 0.2, maxOutputTokens: 1024 },
      safetySettings: [
        { category: "HARM_CATEGORY_MEDICAL", threshold: "BLOCK_NONE" },
        { category: "HARM_CATEGORY_DANGEROUS_CONTENT", threshold: "BLOCK_MEDIUM_AND_ABOVE" },
      ],
    },
    { headers: { "x-goog-api-key": GEMINI_API_KEY } }
  );

  const text = response.data.candidates?.[0]?.content?.parts?.[0]?.text ?? "";
  return text;
}

async function callGeminiJson<T>(prompt: string): Promise<T> {
  const raw = await callGemini(prompt);
  const clean = raw.replace(/```json\n?/g, "").replace(/```\n?/g, "").trim();
  try {
    return JSON.parse(clean) as T;
  } catch {
    throw new AppError("PARSE_ERROR", "Gemini no devolvió JSON válido");
  }
}

export interface SymptomAnalysis {
  serviceDetected: string;
  priority: "low" | "medium" | "high" | "urgent";
  confidence: number;
  isEmergency: boolean;
  reasoning: string;
  keywords: string[];
}

export async function interpretSymptoms(symptoms: string): Promise<SymptomAnalysis> {
  const safe = sanitizeInput(symptoms);
  logger.info("Interpreting symptoms", { length: safe.length });

  const prompt = `
Eres un asistente de salud del sistema SUS Bolivia. Analiza los síntomas del paciente y clasifica cuál servicio médico necesita.

REGLAS CRÍTICAS:
- NUNCA diagnostiques enfermedades
- NUNCA prescribas medicamentos
- Solo clasifica el tipo de servicio médico necesario
- Si detectas emergencia, márcala explícitamente

Síntomas: "${safe}"

Responde SOLO en JSON válido sin markdown:
{
  "serviceDetected": "medicina general | pediatría | ginecología | odontología | emergencias | laboratorio | radiología | otro",
  "priority": "low | medium | high | urgent",
  "confidence": 0.0-1.0,
  "isEmergency": true/false,
  "reasoning": "explicación breve en español",
  "keywords": ["síntoma1", "síntoma2"]
}`;

  return callGeminiJson<SymptomAnalysis>(prompt);
}

export interface EmergencyAnalysis {
  isEmergency: boolean;
  riskLevel: "low" | "medium" | "high" | "critical";
  immediateAction: string;
  recommendedHospital: string;
  calmerMessage: string;
}

export async function detectEmergency(symptoms: string): Promise<EmergencyAnalysis> {
  const safe = sanitizeInput(symptoms);
  logger.info("Emergency detection", { length: safe.length });

  const prompt = `
Eres un asistente de triaje de emergencias para SUS Bolivia.

REGLAS:
- NUNCA diagnostiques
- Evalúa solo el nivel de urgencia
- En Bolivia los números de emergencia son 118 (policía) y 168 (ambulancia)

Síntomas: "${safe}"

Responde SOLO en JSON válido:
{
  "isEmergency": true/false,
  "riskLevel": "low | medium | high | critical",
  "immediateAction": "qué hacer ahora mismo",
  "recommendedHospital": "tipo de establecimiento recomendado",
  "calmerMessage": "mensaje tranquilizador para el paciente en español"
}`;

  return callGeminiJson<EmergencyAnalysis>(prompt);
}

export async function simplifyMedicalLanguage(text: string): Promise<string> {
  const safe = sanitizeInput(text);

  const prompt = `
Eres un asistente de salud de Bolivia. Traduce el siguiente texto médico a un lenguaje simple y amigable para un paciente sin educación médica. Usa un máximo de 3 oraciones cortas en español boliviano.

Texto: "${safe}"

Responde solo con el texto simplificado, sin comillas ni formato extra.`;

  return callGemini(prompt);
}
