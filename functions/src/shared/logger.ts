import * as functions from "firebase-functions";

export const logger = {
  info: (msg: string, data?: Record<string, unknown>) =>
    functions.logger.info(msg, data),
  warn: (msg: string, data?: Record<string, unknown>) =>
    functions.logger.warn(msg, data),
  error: (msg: string, data?: Record<string, unknown>) =>
    functions.logger.error(msg, data),
  debug: (msg: string, data?: Record<string, unknown>) =>
    functions.logger.debug(msg, data),
};
