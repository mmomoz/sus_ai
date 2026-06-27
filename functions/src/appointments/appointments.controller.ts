import * as admin from "firebase-admin";
import { logger } from "../shared/logger";
import { NotFoundError, ValidationError } from "../shared/errors";
import { requireString, requireArray } from "../shared/validator";

const db = () => admin.firestore();
const APPOINTMENTS = "appointments";
const CENTERS = "health_centers";

export interface CreateAppointmentData {
  patientId: string;
  healthCenterId: string;
  serviceId: string;
  date: string;
  time: string;
  symptoms?: string;
  notes?: string;
}

export async function createAppointment(
  uid: string,
  data: Record<string, unknown>
): Promise<{ appointmentId: string }> {
  const patientId = requireString(data.patientId, "patientId");
  const healthCenterId = requireString(data.healthCenterId, "healthCenterId");
  const serviceId = requireString(data.serviceId, "serviceId");
  const date = requireString(data.date, "date");
  const time = requireString(data.time, "time");

  if (uid !== patientId) {
    throw new ValidationError("No puedes crear citas para otros pacientes");
  }

  // Check slot availability
  const existing = await db()
    .collection(APPOINTMENTS)
    .where("healthCenterId", "==", healthCenterId)
    .where("date", "==", date)
    .where("time", "==", time)
    .where("status", "in", ["pending", "confirmed"])
    .get();

  if (!existing.empty) {
    throw new ValidationError("El horario seleccionado ya no está disponible");
  }

  const ref = db().collection(APPOINTMENTS).doc();
  const now = admin.firestore.FieldValue.serverTimestamp();

  await ref.set({
    id: ref.id,
    patientId,
    healthCenterId,
    serviceId,
    date,
    time,
    status: "pending",
    symptoms: data.symptoms ?? null,
    notes: data.notes ?? null,
    createdAt: now,
    updatedAt: now,
  });

  logger.info("Appointment created", { appointmentId: ref.id, patientId, date, time });
  return { appointmentId: ref.id };
}

export async function cancelAppointment(
  uid: string,
  appointmentId: string
): Promise<void> {
  const doc = await db().collection(APPOINTMENTS).doc(appointmentId).get();
  if (!doc.exists) throw new NotFoundError("Cita");

  const data = doc.data()!;
  if (data.patientId !== uid) {
    throw new ValidationError("No puedes cancelar una cita que no te pertenece");
  }
  if (!["pending", "confirmed"].includes(data.status)) {
    throw new ValidationError("La cita no puede ser cancelada en su estado actual");
  }

  await doc.ref.update({
    status: "cancelled",
    cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  logger.info("Appointment cancelled", { appointmentId, uid });
}

export async function getAvailableSlots(
  healthCenterId: string,
  date: string
): Promise<string[]> {
  const centerDoc = await db().collection(CENTERS).doc(healthCenterId).get();
  if (!centerDoc.exists) throw new NotFoundError("Centro de salud");

  const centerData = centerDoc.data()!;
  const allSlots: string[] = centerData.availableSlots ?? defaultSlots();

  const booked = await db()
    .collection(APPOINTMENTS)
    .where("healthCenterId", "==", healthCenterId)
    .where("date", "==", date)
    .where("status", "in", ["pending", "confirmed"])
    .get();

  const bookedTimes = new Set(booked.docs.map((d) => d.data().time as string));
  return allSlots.filter((slot) => !bookedTimes.has(slot));
}

export async function rescheduleAppointment(
  uid: string,
  appointmentId: string,
  newDate: string,
  newTime: string
): Promise<void> {
  const doc = await db().collection(APPOINTMENTS).doc(appointmentId).get();
  if (!doc.exists) throw new NotFoundError("Cita");

  const data = doc.data()!;
  if (data.patientId !== uid) {
    throw new ValidationError("No puedes reprogramar una cita que no te pertenece");
  }

  const available = await getAvailableSlots(data.healthCenterId, newDate);
  if (!available.includes(newTime)) {
    throw new ValidationError("El nuevo horario no está disponible");
  }

  await doc.ref.update({
    date: newDate,
    time: newTime,
    status: "rescheduled",
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  logger.info("Appointment rescheduled", { appointmentId, newDate, newTime });
}

function defaultSlots(): string[] {
  return [
    "08:00", "08:30", "09:00", "09:30", "10:00", "10:30",
    "11:00", "11:30", "14:00", "14:30", "15:00", "15:30",
    "16:00", "16:30",
  ];
}
