import * as admin from "firebase-admin";
import { logger } from "../shared/logger";
import { requireString, sanitizeInput } from "../shared/validator";
import { interpretSymptoms } from "../gemini/gemini.controller";

const db = () => admin.firestore();

export interface VoiceRequestData {
  patientId: string;
  transcribedText: string;
  sessionId?: string;
  locale?: string;
}

export interface VoiceResponse {
  requestId: string;
  intent: string;
  response: string;
  action?: "navigate" | "book_appointment" | "call_emergency" | "show_info";
  actionData?: Record<string, unknown>;
}

const NAVIGATION_INTENTS: Record<string, string[]> = {
  citas: ["cita", "turno", "reservar", "agendar", "horario"],
  centros: ["centro de salud", "hospital", "clínica", "cerca", "donde atender"],
  emergencia: ["emergencia", "urgente", "ayuda", "me duele mucho", "accidente"],
  perfil: ["perfil", "mis datos", "mi información"],
  configuracion: ["configuración", "ajustes", "accesibilidad"],
};

function detectIntent(text: string): string {
  const lower = text.toLowerCase();
  for (const [intent, keywords] of Object.entries(NAVIGATION_INTENTS)) {
    if (keywords.some((kw) => lower.includes(kw))) return intent;
  }
  return "symptoms";
}

export async function processVoiceRequest(
  uid: string,
  data: Record<string, unknown>
): Promise<VoiceResponse> {
  const patientId = requireString(data.patientId, "patientId");
  const rawText = requireString(data.transcribedText, "transcribedText");

  if (uid !== patientId) throw new Error("No autorizado");

  const safeText = sanitizeInput(rawText);
  const intent = detectIntent(safeText);

  logger.info("Voice request", { uid, intent, length: safeText.length });

  const ref = db().collection("voice_requests").doc();
  const now = admin.firestore.FieldValue.serverTimestamp();

  let response: VoiceResponse;

  if (intent === "emergencia") {
    response = {
      requestId: ref.id,
      intent,
      response:
        "Entendido. Voy a conectarte con el servicio de emergencias. En Bolivia puedes llamar al 168 para ambulancias o al 118 para la policía.",
      action: "call_emergency",
    };
  } else if (intent === "symptoms") {
    const analysis = await interpretSymptoms(safeText);
    response = {
      requestId: ref.id,
      intent: "symptoms",
      response: `Según lo que me describes, te recomiendo ir a ${analysis.serviceDetected}. ${analysis.reasoning}`,
      action: analysis.isEmergency ? "call_emergency" : "navigate",
      actionData: {
        service: analysis.serviceDetected,
        priority: analysis.priority,
        isEmergency: analysis.isEmergency,
      },
    };
  } else {
    const actionMap: Record<string, VoiceResponse["action"]> = {
      citas: "navigate",
      centros: "navigate",
      perfil: "navigate",
      configuracion: "navigate",
    };

    const screenMap: Record<string, string> = {
      citas: "/appointments",
      centros: "/centers",
      perfil: "/profile",
      configuracion: "/settings",
    };

    response = {
      requestId: ref.id,
      intent,
      response: `Te llevo a ${intent}.`,
      action: actionMap[intent],
      actionData: { route: screenMap[intent] },
    };
  }

  await ref.set({
    id: ref.id,
    patientId,
    transcribedText: safeText,
    intent,
    response: response.response,
    action: response.action ?? null,
    actionData: response.actionData ?? null,
    sessionId: data.sessionId ?? null,
    locale: data.locale ?? "es-BO",
    createdAt: now,
  });

  return response;
}
