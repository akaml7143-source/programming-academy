import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:serious_python/bridge.dart';
import 'package:serious_python/serious_python.dart';

/// Long-lived bridge to the restricted Python teaching interpreter.
class PythonRuntimeService {
  PythonRuntimeService._();
  static final PythonRuntimeService instance = PythonRuntimeService._();
  static const String _portVariable = 'ACADEMY_PYTHON_BRIDGE_PORT';

  final StreamController<Map<String, dynamic>> _events =
      StreamController<Map<String, dynamic>>.broadcast();
  PythonBridge? _bridge;
  StreamSubscription<Uint8List>? _subscription;
  Future<void>? _startup;
  Completer<void>? _ready;

  Stream<Map<String, dynamic>> get events => _events.stream;

  Future<void> _ensureStarted() {
    if (_ready?.isCompleted == true) return Future<void>.value();
    return _startup ??= _start();
  }

  Future<void> _start() async {
    _ready = Completer<void>();
    final bridge = PythonBridge();
    _bridge = bridge;
    _subscription = bridge.messages.listen((bytes) {
      try {
        final decoded = jsonDecode(utf8.decode(bytes, allowMalformed: true));
        if (decoded is Map<String, dynamic>) {
          _events.add(decoded);
          if (decoded['event'] == 'ready' && !(_ready?.isCompleted ?? true)) {
            _ready!.complete();
          }
        }
      } catch (_) {}
    });

    unawaited(SeriousPython.run(
      environmentVariables: {_portVariable: bridge.port.toString()},
      sync: false,
    ).catchError((Object error) {
      if (!(_ready?.isCompleted ?? true)) _ready!.completeError(error);
      return null;
    }));

    try {
      await _ready!.future.timeout(const Duration(seconds: 45));
    } catch (_) {
      await _subscription?.cancel();
      _bridge?.close();
      _bridge = null;
      _ready = null;
      _startup = null;
      rethrow;
    }
  }

  Future<void> _send(Map<String, dynamic> command) async {
    await _ensureStarted();
    final bridge = _bridge;
    if (bridge == null) throw StateError('Python runtime is not initialized.');
    final bytes = Uint8List.fromList(utf8.encode(jsonEncode(command)));
    final deadline = DateTime.now().add(const Duration(seconds: 8));
    while (DateTime.now().isBefore(deadline)) {
      if (bridge.send(bytes)) return;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    throw TimeoutException('لم يستجب مشغّل Python.');
  }

  Future<void> runCode(String source, {required String runId}) =>
      _send({'op': 'run', 'source': source, 'run_id': runId});
  Future<void> submitInput(String requestId, String value) =>
      _send({'op': 'input', 'request_id': requestId, 'value': value});
  Future<void> cancel() => _send({'op': 'cancel'});
}
