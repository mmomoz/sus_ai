import * as admin from "firebase-admin";
import { logger } from "../shared/logger";
import { requireString, isValidPhoneFormat } from "../shared/validator";
import { ValidationError, NotFoundError } from "../shared/errors";

const db = () => admin.firestore();

export interface CaregiverData {
  patientId: string;
  name: string;
  phone: string;
  relationship: string;
  notifyOnAppointment: boolean;
  notifyOnEmergency: boolean;
}

export async function registerCaregiver(
  uid: string,
  data: Record<string, unknown>
): Promise<{ caregiverId: string }> {
  const patientId = requireString(data.patientId, "patientId");
  const name = requireString(data.name, "name");
  const phone = requireString(data.phone, "phone");
  const relationship = requireString(data.relationship, "relationship");

  if (uid !== patientId) throw new ValidationError("No autorizado");
  if (!isValidPhoneFormat(phone)) throw new ValidationError("Formato de teléfono inválido");

  const ref = db().collection("caregivers").doc();
  await ref.set({
    id: ref.id,
    patientId,
    name,
    phone,
    relationship,
    notifyOnAppointment: data.notifyOnAppointment ?? true,
    notifyOnEmergency: data.notifyOnEmergency ?? true,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  logger.info("Caregiver registered", { caregiverId: ref.id, patientId });
  return { caregiverId: ref.id };
}

export async function buildWhatsAppMessage(
  uid: string,
  data: Record<string, unknown>
): Promise<{ url: string; message: string }> {
  const caregiverId = requireString(data.caregiverId, "caregiverId");
  const messageType = requireString(data.messageType, "messageType") as
    | "appointment"
    | "emergency"
    | "reminder";

  const caregiverDoc = await db().collection("caregivers").doc(caregiverId).get();
  if (!caregiverDoc.exists) throw new NotFoundError("Cuidador");

  const caregiver = caregiverDoc.data()!;
  if (caregiver.patientId !== uid) throw new ValidationError("No autorizado");

  const patientDoc = await db().collection("users").doc(uid).get();
  const patientName = patientDoc.exists ? patientDoc.data()?.fullName ?? "Tu familiar" : "Tu familiar";

  let message: string;

  switch (messageType) {
    case "emergency":
      message = encodeURIComponent(
        `🚨 ALERTA DE EMERGENCIA\n\n${patientName} necesita ayuda urgente.\n\nPor favor comunícate inmediatamente.\n📞 Ambulancia Bolivia: 168\n📞 Policía: 118`
      );
      break;
    case "appointment": {
      const apptId = data.appointmentId as string | undefined;
      const apptDate = data.date as string | undefined;
      const apptTime = data.time as string | undefined;
      message = encodeURIComponent(
        `📅 CITA MÉDICA\n\n${patientName} tiene una cita médica.\n📆 Fecha: ${apptDate ?? "—"}\n🕐 Hora: ${apptTime ?? "—"}\n\nRecuerda acompañarle si es necesario.`
      );
      break;
    }
    default:
      message = encodeURIComponent(
        `🔔 Recordatorio de ${patientName}: tiene una cita médica próxima. Por favor apóyale.`
      );
  }

  const phone = caregiver.phone.replace(/\D/g, "");
  const url = `https://wa.me/591${phone}?text=${message}`;

  return { url, message: decodeURIComponent(message) };
}
