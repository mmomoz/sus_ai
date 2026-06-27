import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/auth_user_model.dart';

abstract class AuthRemoteDataSource {
  Stream<AuthUserModel?> get authStateChanges;
  AuthUserModel? get currentUser;

  Future<AuthUserModel> signInAnonymously();
  Future<String> sendPhoneVerificationCode(String phoneNumber);
  Future<AuthUserModel> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  });
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _auth;

  AuthRemoteDataSourceImpl(this._auth);

  @override
  Stream<AuthUserModel?> get authStateChanges =>
      _auth.authStateChanges().map(
        (user) => user != null ? AuthUserModel.fromFirebase(user) : null,
      );

  @override
  AuthUserModel? get currentUser {
    final user = _auth.currentUser;
    return user != null ? AuthUserModel.fromFirebase(user) : null;
  }

  @override
  Future<AuthUserModel> signInAnonymously() async {
    try {
      final credential = await _auth.signInAnonymously();
      AppLogger.firebase('Anonymous sign-in: ${credential.user?.uid}');
      return AuthUserModel.fromFirebase(credential.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _mapError(e.code), code: e.code, originalError: e);
    }
  }

  @override
  Future<String> sendPhoneVerificationCode(String phoneNumber) async {
    String? resolvedId;
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (_) {},
      verificationFailed: (e) {
        throw AuthException(message: _mapError(e.code), code: e.code, originalError: e);
      },
      codeSent: (verificationId, _) => resolvedId = verificationId,
      codeAutoRetrievalTimeout: (_) {},
    );
    if (resolvedId == null) {
      throw const AuthException(message: 'No se pudo enviar el código SMS');
    }
    return resolvedId!;
  }

  @override
  Future<AuthUserModel> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final result = await _auth.signInWithCredential(credential);
      return AuthUserModel.fromFirebase(result.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _mapError(e.code), code: e.code, originalError: e);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  String _mapError(String code) => switch (code) {
    'invalid-phone-number' => 'Número de teléfono inválido',
    'invalid-verification-code' => 'Código SMS incorrecto',
    'session-expired' => 'El código expiró. Solicita uno nuevo.',
    'too-many-requests' => 'Demasiados intentos. Espera unos minutos.',
    'network-request-failed' => 'Sin conexión a internet',
    _ => 'Error de autenticación ($code)',
  };
}
