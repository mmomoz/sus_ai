import * as functions from "firebase-functions";

export class AppError extends Error {
  constructor(
    public readonly code: string,
    message: string,
    public readonly statusCode: number = 500
  ) {
    super(message);
    this.name = "AppError";
  }
}

export class ValidationError extends AppError {
  constructor(message: string) {
    super("INVALID_ARGUMENT", message, 400);
  }
}

export class NotFoundError extends AppError {
  constructor(resource: string) {
    super("NOT_FOUND", `${resource} no encontrado`, 404);
  }
}

export class UnauthorizedError extends AppError {
  constructor() {
    super("UNAUTHENTICATED", "No autorizado", 401);
  }
}

export function toHttpsError(
  err: unknown
): functions.https.HttpsError {
  if (err instanceof ValidationError) {
    return new functions.https.HttpsError("invalid-argument", err.message);
  }
  if (err instanceof NotFoundError) {
    return new functions.https.HttpsError("not-found", err.message);
  }
  if (err instanceof UnauthorizedError) {
    return new functions.https.HttpsError("unauthenticated", err.message);
  }
  if (err instanceof AppError) {
    return new functions.https.HttpsError("internal", err.message);
  }
  const message = err instanceof Error ? err.message : "Error interno del servidor";
  return new functions.https.HttpsError("internal", message);
}
