import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in_anonymously.dart';
import '../../domain/usecases/sign_out.dart';
import '../../../../shared/models/result.dart';

// Auth state stream — rebuilds widgets whenever auth changes
final authStateProvider = StreamProvider<AuthUserEntity?>((ref) {
  return sl<AuthRepository>().authStateChanges;
});

// Current user (sync snapshot)
final currentUserProvider = Provider<AuthUserEntity?>((ref) {
  return ref.watch(authStateProvider).valueOrNull;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user != null;
});

// Auth actions
final authActionsProvider = Provider<AuthActions>((ref) => AuthActions());

class AuthActions {
  Future<AppResult<AuthUserEntity>> signInAnonymously() =>
      sl<SignInAnonymously>().call(const NoParams());

  Future<AppResult<void>> signOut() =>
      sl<SignOut>().call(const NoParams());
}
