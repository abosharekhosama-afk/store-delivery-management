import 'dart:async';
import 'dart:collection';

class UploadWorker {
  final int maxParallel;
  int _running = 0;
  final Queue<Future Function()> _queue = Queue();

  UploadWorker({this.maxParallel = 3});

  Future<T> run<T>(Future<T> Function() task) {
    final completer = Completer<T>();

    _queue.add(() async {
      try {
        _running++;
        final result = await task();
        completer.complete(result);
      } catch (e) {
        completer.completeError(e);
      } finally {
        _running--;
        _next();
      }
    });

    _next();

    return completer.future;
  }

  void _next() {
    if (_running >= maxParallel) return;
    if (_queue.isEmpty) return;

    final task = _queue.removeFirst();
    task();
  }
}

/*
class UploadWorker {
  final int maxParallel;

  UploadWorker({this.maxParallel = 3});

  final List<Future> _runningTasks = [];

  Future<T> run<T>(Future<T> Function() task) async {
    while (_runningTasks.length >= maxParallel) {
      await Future.any(_runningTasks);
      _runningTasks.removeWhere((t) => t.isCompleted);
    }

    final future = task();
    _runningTasks.add(future);

    return await future;
  }
}
*/
