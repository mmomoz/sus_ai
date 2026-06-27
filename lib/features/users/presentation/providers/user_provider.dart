import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/usecases/create_user_profile.dart';
import '../../domain/usecases/get_user_profile.dart';
import '../../domain/usecases/update_user_profile.dart';
import '../../domain/usecases/verify_sus_patient.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';

// Reactive user profile stream tied to auth state
final userProfileProvider = StreamProvider<UserEntity?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  return sl<UserRepository>().watchUserProfile(user.uid);
});

// One-shot fetch
final userProfileFutureProvider = FutureProvider.family<UserEntity?, String>(
  (ref, uid) async {
    final result = await sl<GetUserProfile>().call(uid);
    return result.fold((_) => null, (user) => user);
  },
);

// Verification state
final susVerificationProvider =
    StateNotifierProvider<SusVerificationNotifier, SusVerificationState>(
  (ref) => SusVerificationNotifier(),
);

class SusVerificationState {
  final bool isLoading;
  final bool? isVerified;
  final String? error;

  const SusVerificationState({
    this.isLoading = false,
    this.isVerified,
    this.error,
  });

  SusVerificationState copyWith({
    bool? isLoading,
    bool? isVerified,
    String? error,
  }) =>
      SusVerificationState(
        isLoading: isLoading ?? this.isLoading,
        isVerified: isVerified ?? this.isVerified,
        error: error ?? this.error,
      );
}

class SusVerificationNotifier extends StateNotifier<SusVerificationState> {
  SusVerificationNotifier() : super(const SusVerificationState());

  Future<void> verify({required String ci, required DateTime birthDate}) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await sl<VerifySusPatient>().call(
      VerifySusPatientParams(ci: ci, birthDate: birthDate),
    );
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (verified) => state = state.copyWith(isLoading: false, isVerified: verified),
    );
  }

  Future<UserEntity?> createProfile(UserEntity user) async {
    final result = await sl<CreateUserProfile>().call(user);
    return result.fold((_) => null, (u) => u);
  }

  Future<UserEntity?> updateProfile(UserEntity user) async {
    final result = await sl<UpdateUserProfile>().call(user);
    return result.fold((_) => null, (u) => u);
  }
}
