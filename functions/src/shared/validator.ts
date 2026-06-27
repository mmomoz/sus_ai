import { ValidationError } from "./errors";

export function requireString(value: unknown, field: string): string {
  if (typeof value !== "string" || value.trim() === "") {
    throw new ValidationError(`El campo '${field}' es requerido`);
  }
  return value.trim();
}

export function requireBoolean(value: unknown, field: string): boolean {
  if (typeof value !== "boolean") {
    throw new ValidationError(`El campo '${field}' debe ser verdadero/falso`);
  }
  return value;
}

export function requireArray<T>(value: unknown, field: string): T[] {
  if (!Array.isArray(value)) {
    throw new ValidationError(`El campo '${field}' debe ser una lista`);
  }
  return value as T[];
}

export function optionalString(value: unknown): string | undefined {
  return typeof value === "string" && value.trim() !== "" ? value.trim() : undefined;
}

export function sanitizeInput(input: string): string {
  // Strip characters that could be used in prompt injection
  return input.replace(/[<>"'`\\]/g, "").substring(0, 2000);
}

export function isValidCiFormat(ci: string): boolean {
  return /^\d{5,10}$/.test(ci.trim());
}

export function isValidPhoneFormat(phone: string): boolean {
  return /^[67]\d{7}$/.test(phone.trim());
}

export function assertAuth(
  context: { auth?: { uid: string; token: Record<string, unknown> } }
): asserts context is { auth: { uid: string; token: Record<string, unknown> } } {
  if (!context.auth) {
    throw new Error("Usuario no autenticado");
  }
}
