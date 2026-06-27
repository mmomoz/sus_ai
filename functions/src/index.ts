import * as admin from "firebase-admin";
import * as functions from "firebase-functions";
import { toHttpsError } from "./shared/errors";
import { assertAuth } from "./shared/validator";
import { logger } from "./shared/logger";

// Initialize Firebase Admin once
admin.initializeApp();

// ── Controllers ─────────────────────────────────────────────────────────────
import {
  createAppointment,
  cancelAppointment,
  getAvailableSlots,
  rescheduleAppointment,
} from "./appointments/appointments.controller";

import {
  sendNotificationToUser,
  sendAppointmentReminders,
  markNotificationRead,
} from "./notifications/notifications.controller";

import {
  interpretSymptoms,
  detectEmergency,
  simplifyMedicalLanguage,
} from "./gemini/gemini.controller";

import { handleEmergency } from "./emergency/emergency.controller";

import {
  verifySusPatient,
  updateFcmToken,
  getUserProfile,
  deleteUserAccount,
} from "./users/users.controller";

import { logAnalyticsEvent } from "./analytics/analytics.controller";

import {
  registerCaregiver,
  buildWhatsAppMessage,
} from "./caregiver/caregiver.controller";

import { processVoiceRequest } from "./voice/voice.controller";

// ── Runtime config ───────────────────────────────────────────────────────────
const runtimeOpts: functions.RuntimeOptions = {
  timeoutSeconds: 60,
  memory: "256MB",
};

const heavyOpts: functions.RuntimeOptions = {
  timeoutSeconds: 120,
  memory: "512MB",
};

// ── Helper: wrap a callable handler ─────────────────────────────────────────
type CallableContext = functions.https.CallableContext;
type Handler = (data: Record<string, unknown>, ctx: CallableContext) => Promise<unknown>;

function callable(opts: functions.RuntimeOptions, handler: Handler) {
  return functions.runWith(opts).https.onCall(async (data, context) => {
    try {
      return await handler(data as Record<string, unknown>, context);
    } catch (err) {
      logger.error("Callable error", { error: err });
      throw toHttpsError(err);
    }
  });
}

// ── Appointments ─────────────────────────────────────────────────────────────

export const createAppointmentFn = callable(runtimeOpts, async (data, ctx) => {
  assertAuth(ctx);
  return createAppointment(ctx.auth.uid, data);
});

export const cancelAppointmentFn = callable(runtimeOpts, async (data, ctx) => {
  assertAuth(ctx);
  const id = data.appointmentId as string;
  return cancelAppointment(ctx.auth.uid, id);
});

export const rescheduleAppointmentFn = callable(runtimeOpts, async (data, ctx) => {
  assertAuth(ctx);
  return rescheduleAppointment(
    ctx.auth.uid,
    data.appointmentId as string,
    data.newDate as string,
    data.newTime as string
  );
});

export const getAvailableSlotsFn = callable(runtimeOpts, async (data, _ctx) => {
  return getAvailableSlots(data.healthCenterId as string, data.date as string);
});

// ── Gemini AI ─────────────────────────────────────────────────────────────────

export const interpretSymptomsFn = callable(heavyOpts, async (data, ctx) => {
  assertAuth(ctx);
  return interpretSymptoms(data.symptoms as string);
});

export const detectEmergencyFn = callable(heavyOpts, async (data, ctx) => {
  assertAuth(ctx);
  return detectEmergency(data.symptoms as string);
});

export const simplifyMedicalLanguageFn = callable(heavyOpts, async (data, ctx) => {
  assertAuth(ctx);
  return simplifyMedicalLanguage(data.text as string);
});

// ── Emergency ─────────────────────────────────────────────────────────────────

export const handleEmergencyFn = callable(heavyOpts, async (data, ctx) => {
  assertAuth(ctx);
  return handleEmergency(ctx.auth.uid, data);
});

// ── Voice ─────────────────────────────────────────────────────────────────────

export const processVoiceFn = callable(heavyOpts, async (data, ctx) => {
  assertAuth(ctx);
  return processVoiceRequest(ctx.auth.uid, data);
});

// ── Users ─────────────────────────────────────────────────────────────────────

export const verifySusPatientFn = callable(runtimeOpts, async (data, ctx) => {
  assertAuth(ctx);
  return verifySusPatient(ctx.auth.uid, data);
});

export const updateFcmTokenFn = callable(runtimeOpts, async (data, ctx) => {
  assertAuth(ctx);
  return updateFcmToken(ctx.auth.uid, data.token as string);
});

export const getUserProfileFn = callable(runtimeOpts, async (data, ctx) => {
  assertAuth(ctx);
  return getUserProfile(ctx.auth.uid, data.userId as string);
});

export const deleteAccountFn = callable(runtimeOpts, async (_data, ctx) => {
  assertAuth(ctx);
  return deleteUserAccount(ctx.auth.uid);
});

// ── Notifications ─────────────────────────────────────────────────────────────

export const markNotificationReadFn = callable(runtimeOpts, async (data, ctx) => {
  assertAuth(ctx);
  return markNotificationRead(ctx.auth.uid, data.notificationId as string);
});

// ── Caregiver ─────────────────────────────────────────────────────────────────

export const registerCaregiverFn = callable(runtimeOpts, async (data, ctx) => {
  assertAuth(ctx);
  return registerCaregiver(ctx.auth.uid, data);
});

export const buildWhatsAppMessageFn = callable(runtimeOpts, async (data, ctx) => {
  assertAuth(ctx);
  return buildWhatsAppMessage(ctx.auth.uid, data);
});

// ── Analytics ─────────────────────────────────────────────────────────────────

export const logAnalyticsFn = callable(runtimeOpts, async (data, ctx) => {
  assertAuth(ctx);
  return logAnalyticsEvent(ctx.auth.uid, {
    userId: ctx.auth.uid,
    eventName: data.eventName as string,
    properties: data.properties as Record<string, unknown>,
    sessionId: data.sessionId as string | undefined,
  });
});

// ── Scheduled tasks ───────────────────────────────────────────────────────────

export const dailyAppointmentReminders = functions
  .runWith(runtimeOpts)
  .pubsub.schedule("every day 08:00")
  .timeZone("America/La_Paz")
  .onRun(async () => {
    try {
      await sendAppointmentReminders();
    } catch (err) {
      logger.error("Daily reminders failed", { err });
    }
  });

// ── Firestore triggers ────────────────────────────────────────────────────────

// When an appointment status changes, notify the patient
export const onAppointmentUpdated = functions
  .runWith(runtimeOpts)
  .firestore.document("appointments/{appointmentId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    if (before.status === after.status) return;

    const notifMap: Record<string, { title: string; body: string }> = {
      confirmed: {
        title: "Cita confirmada",
        body: `Tu cita del ${after.date} a las ${after.time} fue confirmada.`,
      },
      cancelled: {
        title: "Cita cancelada",
        body: `Tu cita del ${after.date} fue cancelada.`,
      },
      rescheduled: {
        title: "Cita reprogramada",
        body: `Tu cita fue reprogramada al ${after.date} a las ${after.time}.`,
      },
    };

    const notif = notifMap[after.status as string];
    if (!notif) return;

    try {
      await sendNotificationToUser({
        userId: after.patientId as string,
        type: after.status === "confirmed" ? "appointmentUpdated" : "appointmentCancelled",
        title: notif.title,
        body: notif.body,
        data: { appointmentId: context.params.appointmentId },
      });
    } catch (err) {
      logger.error("Appointment notification failed", {
        appointmentId: context.params.appointmentId,
        err,
      });
    }
  });
