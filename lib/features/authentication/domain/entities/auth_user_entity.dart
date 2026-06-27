import 'package:equatable/equatable.dart';

class AuthUserEntity extends Equatable {
  final String uid;
  final String? phone;
  final String? email;
  final bool isAnonymous;
  final bool isVerified;
  final DateTime? lastSignIn;

  const AuthUserEntity({
    required this.uid,
    this.phone,
    this.email,
    this.isAnonymous = false,
    this.isVerified = false,
    this.lastSignIn,
  });

  bool get hasPhone => phone != null && phone!.isNotEmpty;

  @override
  List<Object?> get props => [uid, phone, email, isAnonymous, isVerified];
}
