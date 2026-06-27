import * as admin from "firebase-admin";
import { logger } from "../shared/logger";
import { requireString } from "../shared/validator";
import { detectEmergency } from "../gemini/gemini.controller";
import { sendNotificationToUser } from "../notifications/notifications.controller";

const db = () => admin.firestore();

export interface EmergencyEventData {
  patientId: string;
  symptoms: string;
  location?: { lat: number; lng: number };
  caregiverId?: string;
}

export interface EmergencyResult {
  eventId: string;
  riskLevel: string;
  immediateAction: string;
  calmerMessage: string;
  isEmergency: boolean;
}

const EMERGENCY_KEYWORDS_ES = [
  "no respira", "inconsciente", "sangrado severo", "convulsión",
  "paro cardiaco", "infarto", "derrame", "no puedo respirar",
  "me muero", "perdió el conocimiento", "no despierta",
  "accidente grave", "quemadura grave", "veneno", "sobredosis",
];

export async function handleEmergency(
  uid: string,
  data: Record<string, unknown>
): Promise<EmergencyResult> {
  const patientId = requireString(data.patientId, "patientId");
  const symptoms = requireString(data.symptoms, "symptoms");

  if (uid !== patientId) throw new Error("No autorizado");

  // Quick keyword pre-check before calling Gemini
  const lower = symptoms.toLowerCase();
  const hasEmergencyKeyword = EMERGENCY_KEYWORDS_ES.some((kw) => lower.includes(kw));

  const analysis = await detectEmergency(symptoms);

  // Persist event
  const eventRef = db().collection("emergency_events").doc();
  await eventRef.set({
    id: eventRef.id,
    patientId,
    symptoms,
    riskLevel: analysis.riskLevel,
    isEmergency: analysis.isEmergency || hasEmergencyKeyword,
    immediateAction: analysis.immediateAction,
    calmerMessage: analysis.calmerMessage,
    location: data.location ?? null,
    caregiverId: data.caregiverId ?? null,
    status: "active",
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  logger.info("Emergency event created", {
    eventId: eventRef.id,
    riskLevel: analysis.riskLevel,
    isEmergency: analysis.isEmergency,
  });

  // Notify caregiver if registered
  if (data.caregiverId) {
    const caregiverDoc = await db()
      .collection("caregivers")
      .doc(data.caregiverId as string)
      .get();

    if (caregiverDoc.exists) {
      const caregiver = caregiverDoc.data()!;
      if (caregiver.userId) {
        await sendNotificationToUser({
          userId: caregiver.userId,
          type: "emergencyAlert",
          title: "ALERTA DE EMERGENCIA",
          body: `Tu familiar necesita ayuda urgente. Riesgo: ${analysis.riskLevel}`,
          data: { eventId: eventRef.id, patientId },
        }).catch((err) => logger.error("Failed to notify caregiver", { err }));
      }
    }
  }

  return {
    eventId: eventRef.id,
    riskLevel: analysis.riskLevel,
    immediateAction: analysis.immediateAction,
    calmerMessage: analysis.calmerMessage,
    isEmergency: analysis.isEmergency || hasEmergencyKeyword,
  };
}
