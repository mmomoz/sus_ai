import * as admin from "firebase-admin";
import { logger } from "../shared/logger";
import { sanitizeInput } from "../shared/validator";

const db = () => admin.firestore();

export interface AnalyticsEvent {
  userId: string;
  eventName: string;
  properties?: Record<string, unknown>;
  sessionId?: string;
}

export async function logAnalyticsEvent(
  uid: string,
  data: AnalyticsEvent
): Promise<void> {
  const safeEventName = sanitizeInput(data.eventName).substring(0, 100);

  await db().collection("analytics_events").add({
    userId: uid,
    eventName: safeEventName,
    properties: data.properties ?? {},
    sessionId: data.sessionId ?? null,
    platform: "mobile",
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
  });
}

export async function logAuditEvent(
  uid: string,
  action: string,
  resource: string,
  resourceId: string,
  metadata?: Record<string, unknown>
): Promise<void> {
  await db().collection("audit_logs").add({
    userId: uid,
    action,
    resource,
    resourceId,
    metadata: metadata ?? {},
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
  });
  logger.info("Audit log created", { uid, action, resource, resourceId });
}
