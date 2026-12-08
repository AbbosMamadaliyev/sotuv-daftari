import 'dart:isolate';

/// Runs heavy pure work (encoding or reading a whole backup) away from the
/// UI isolate, so the screen keeps animating.
abstract interface class BackgroundWork {
  Future<T> run<T>(T Function() work);
}

/// A short-lived isolate per job ([Isolate.run]).
final class IsolateWork implements BackgroundWork {
  const IsolateWork();

  @override
  Future<T> run<T>(T Function() work) => Isolate.run(work);
}

/// Runs the work right here (widget tests: their fake clock can't wait for
/// another isolate).
final class InlineWork implements BackgroundWork {
  const InlineWork();

  @override
  Future<T> run<T>(T Function() work) async => work();
}
