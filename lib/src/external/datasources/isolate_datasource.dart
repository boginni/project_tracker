import 'dart:async';
import 'dart:isolate';

class IsolateDatasource {
  const IsolateDatasource();

  Future<T> run<T>(FutureOr<T> Function() work) => Isolate.run(work);
}
