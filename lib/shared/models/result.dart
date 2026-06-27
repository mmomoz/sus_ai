import 'package:dartz/dartz.dart';
import '../../core/failures/failure.dart';

// The canonical return type for every UseCase and Repository method.
// Left = Failure, Right = Success value.
typedef AppResult<T> = Either<Failure, T>;

// Convenience constructors
AppResult<T> success<T>(T value) => Right(value);
AppResult<T> failure<T>(Failure f) => Left(f);

// UseCase base class
abstract class UseCase<R, Params> {
  Future<AppResult<R>> call(Params params);
}

// For usecases that take no parameters
class NoParams {
  const NoParams();
}

// For stream-based usecases
abstract class StreamUseCase<R, Params> {
  Stream<AppResult<R>> call(Params params);
}
