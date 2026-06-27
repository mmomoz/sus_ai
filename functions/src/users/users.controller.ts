import * as admin from "firebase-admin";
import * as crypto from "crypto";
import { logger } from "../shared/logger";
import { requireString, isValidCiFormat } from "../shared/validator";
import { ValidationError, NotFoundError } from "../shared/errors";

const db = () => admin.firestore();
const SALT = process.env.ENCRYPTION_SALT ?? "sus-bolivia-default-salt";

function hashCi(ci: string): string {
  return crypto
    .createHmac("sha256", SALT)
    .update(ci.trim().toLowerCase())
    .digest("hex");
}

export async function verifySusPatient(
  uid: string,
  data: Record<string, unknown>
): Promise<{ verified: boolean; userId?: string }> {
  const ci = requireString(data.ci, "ci");
  const birthDate = requireString(data.birthDate, "birthDate");

  if (!isValidCiFormat(ci)) {
    throw new ValidationError("Formato de CI inválido");
  }

  const hashedCi = hashCi(ci);

  const snapshot = await db()
    .collection("users")
    .where("ciHash", "==", hashedCi)
    .where("birthDate", "==", birthDate)
    .limit(1)
    .get();

  if (snapshot.empty) {
    logger.info("SUS patient not found", { uid });
    return { verified: false };
  }

  logger.info("SUS patient verified", { uid });
  return { verified: true, userId: snapshot.docs[0].id };
}

export async function updateFcmToken(uid: string, token: string): Promise<void> {
  await db().collection("users").doc(uid).update({
    fcmToken: token,
    fcmUpdatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });
  logger.info("FCM token updated", { uid });
}

export async function getUserProfile(
  requestingUid: string,
  targetUserId: string
): Promise<Record<string, unknown>> {
  if (requestingUid !== targetUserId) {
    throw new ValidationError("Solo puedes acceder a tu propio perfil");
  }

  const doc = await db().collection("users").doc(targetUserId).get();
  if (!doc.exists) throw new NotFoundError("Usuario");

  const data = doc.data()!;
  // Strip sensitive fields before returning
  const { ciHash: _ciHash, fcmToken: _fcmToken, ...safeData } = data;
  return safeData;
}

export async function deleteUserAccount(uid: string): Promise<void> {
  const batch = db().batch();

  // Anonymize user document instead of hard delete for audit trail
  const userRef = db().collection("users").doc(uid);
  batch.update(userRef, {
    fullName: "Usuario eliminado",
    phone: null,
    email: null,
    ciHash: null,
    fcmToken: null,
    deletedAt: admin.firestore.FieldValue.serverTimestamp(),
    isDeleted: true,
  });

  await batch.commit();

  // Delete Firebase Auth account
  await admin.auth().deleteUser(uid);
  logger.info("User account deleted", { uid });
}
