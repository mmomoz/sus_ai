import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/auth_user_entity.dart';

class AuthUserModel extends AuthUserEntity {
  const AuthUserModel({
    required super.uid,
    super.phone,
    super.email,
    super.isAnonymous,
    super.isVerified,
    super.lastSignIn,
  });

  factory AuthUserModel.fromFirebase(User user) => AuthUserModel(
        uid: user.uid,
        phone: user.phoneNumber,
        email: user.email,
        isAnonymous: user.isAnonymous,
        isVerified: user.emailVerified,
        lastSignIn: user.metadata.lastSignInTime,
      );

  AuthUserEntity toEntity() => AuthUserEntity(
        uid: uid,
        phone: phone,
        email: email,
        isAnonymous: isAnonymous,
        isVerified: isVerified,
        lastSignIn: lastSignIn,
      );
}
