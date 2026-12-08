import 'dart:async';
import 'dart:isolate';

class BackgroundRunner {
  const BackgroundRunner();

  Future<T> run<T>(FutureOr<T> Function() work) => Isolate.run(work);
}
