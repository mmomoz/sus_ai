import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../../config/env_config.dart';

class SecurityService {
  SecurityService._();

  // Hash CI for safe storage (never store raw CI)
  static String hashCi(String ci) {
    final salt = EnvConfig.encryptionSalt;
    final bytes = utf8.encode('$salt:$ci');
    return sha256.convert(bytes).toString();
  }

  // Sanitize free-text user input before sending to Gemini
  static String sanitizeInput(String input) {
    return input
        .trim()
        .replaceAll(RegExp(r"""[<>"'`\\]"""), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .substring(0, input.length.clamp(0, 2000));
  }

  // Validate that a string contains no injection patterns
  static bool isSafeInput(String input) {
    const dangerousPatterns = [
      r'<script',
      r'javascript:',
      r'data:text',
      r'DROP TABLE',
      r'DELETE FROM',
      r'INSERT INTO',
      r"'; --",
    ];
    final lower = input.toLowerCase();
    return !dangerousPatterns.any((p) => lower.contains(p.toLowerCase()));
  }

  // Mask CI for display (show only last 3 digits)
  static String maskCi(String ci) {
    if (ci.length <= 3) return '***';
    return '${'*' * (ci.length - 3)}${ci.substring(ci.length - 3)}';
  }

  // Mask phone for display
  static String maskPhone(String phone) {
    if (phone.length < 4) return '****';
    return '${phone.substring(0, 3)}****${phone.substring(phone.length - 1)}';
  }

  // Generate a deterministic but anonymized user identifier for analytics
  static String anonymousAnalyticsId(String uid) {
    final bytes = utf8.encode('analytics:$uid');
    return sha256.convert(bytes).toString().substring(0, 16);
  }
}
