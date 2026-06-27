import * as admin from "firebase-admin";
import { logger } from "../shared/logger";
import { requireString } from "../shared/validator";
import { NotFoundError } from "../shared/errors";

const db = () => admin.firestore();
const messaging = () => admin.messaging();

export type NotificationType =
  | "appointmentReminder"
  | "emergencyAlert"
  | "caregiverNotification"
  | "appointmentUpdated"
  | "appointmentCancelled"
  | "general";

export interface SendNotificationData {
  userId: string;
  type: NotificationType;
  title: string;
  body: string;
  data?: Record<string, string>;
}

export async function sendNotificationToUser(
  payload: SendNotificationData
): Promise<void> {
  const { userId, type, title, body, data } = payload;

  // Get FCM token from user doc
  const userDoc = await db().collection("users").doc(userId).get();
  if (!userDoc.exists) throw new NotFoundError("Usuario");

  const fcmToken: string | undefined = userDoc.data()?.fcmToken;

  // Persist notification regardless of FCM token
  const notifRef = db().collection("notifications").doc();
  await notifRef.set({
    id: notifRef.id,
    userId,
    type,
    title,
    body,
    data: data ?? {},
    read: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  if (fcmToken) {
    await messaging().send({
      token: fcmToken,
      notification: { title, body },
      data: { type, notificationId: notifRef.id, ...data },
      android: { priority: type === "emergencyAlert" ? "high" : "normal" },
      apns: {
        payload: {
          aps: {
            sound: type === "emergencyAlert" ? "default" : undefined,
          },
        },
      },
    });
    logger.info("FCM sent", { userId, type });
  } else {
    logger.warn("No FCM token for user", { userId });
  }
}

export async function sendAppointmentReminders(): Promise<void> {
  const tomorrow = new Date();
  tomorrow.setDate(tomorrow.getDate() + 1);
  const dateStr = tomorrow.toISOString().split("T")[0];

  const snapshot = await db()
    .collection("appointments")
    .where("date", "==", dateStr)
    .where("status", "in", ["pending", "confirmed"])
    .get();

  const sends = snapshot.docs.map(async (doc) => {
    const appt = doc.data();
    try {
      await sendNotificationToUser({
        userId: appt.patientId,
        type: "appointmentReminder",
        title: "Recordatorio de cita",
        body: `Tienes una cita mañana a las ${appt.time}`,
        data: { appointmentId: doc.id },
      });
    } catch (err) {
      logger.error("Failed to send reminder", { appointmentId: doc.id, err });
    }
  });

  await Promise.allSettled(sends);
  logger.info("Appointment reminders sent", { count: snapshot.size, date: dateStr });
}

export async function markNotificationRead(
  uid: string,
  notificationId: string
): Promise<void> {
  const notifDoc = await db().collection("notifications").doc(notificationId).get();
  if (!notifDoc.exists) throw new NotFoundError("Notificación");
  if (notifDoc.data()?.userId !== uid) {
    throw new Error("No autorizado");
  }
  await notifDoc.ref.update({ read: true });
}
