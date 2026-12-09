import 'dart:async';

//for recursive suggestion
class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({this.delay = const Duration(milliseconds: 400)});

  Future<T> run<T>(Future<T> Function() action) {
    _timer?.cancel();
    final completer = Completer<T>();

    _timer = Timer(const Duration(milliseconds: 400), () async {
      try {
        completer.complete(await action());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });

    return completer.future;
  }

  void dispose() => _timer?.cancel();
}
