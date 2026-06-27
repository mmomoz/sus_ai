import '../../../../shared/models/result.dart';
import '../entities/auth_user_entity.dart';
import '../repositories/auth_repository.dart';

class SignInWithPhoneParams {
  final String verificationId;
  final String smsCode;

  const SignInWithPhoneParams({
    required this.verificationId,
    required this.smsCode,
  });
}

class SendPhoneCodeParams {
  final String phoneNumber;
  const SendPhoneCodeParams(this.phoneNumber);
}

class SignInWithPhone extends UseCase<AuthUserEntity, SignInWithPhoneParams> {
  final AuthRepository _repository;

  SignInWithPhone(this._repository);

  @override
  Future<AppResult<AuthUserEntity>> call(SignInWithPhoneParams params) =>
      _repository.verifyPhoneCode(
        verificationId: params.verificationId,
        smsCode: params.smsCode,
      );

  Future<AppResult<String>> sendCode(SendPhoneCodeParams params) =>
      _repository.sendPhoneVerificationCode(params.phoneNumber);
}
