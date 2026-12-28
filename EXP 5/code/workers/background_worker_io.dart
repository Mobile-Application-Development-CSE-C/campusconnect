import 'dart:async';
import 'dart:isolate';

import 'background_worker.dart';

class _IsolateWorkerHandle implements BackgroundTaskHandle {
  Isolate? _isolate;
  ReceivePort? _receivePort;
  final void Function() _onCancelled;
  bool _finished = false;

  _IsolateWorkerHandle(this._onCancelled);

  void attach(Isolate isolate, ReceivePort port) {
    _isolate = isolate;
    _receivePort = port;
  }

  void markFinished() {
    _finished = true;
    _receivePort?.close();
    _receivePort = null;
    _isolate = null;
  }

  @override
  void cancel() {
    if (_finished) return;
    _finished = true;
    _isolate?.kill(priority: Isolate.immediate);
    _receivePort?.close();
    _receivePort = null;
    _isolate = null;
    _onCancelled();
  }
}

void _isolateEntryPoint(Map<String, dynamic> args) {
  final sendPort = args['sendPort'] as SendPort;
  final taskName = args['taskName'] as String;
  final stepDelayMs = args['stepDelayMs'] as int;

  const totalSteps = 10;
  final stages = [
    'Initializing background worker thread...',
    'Loading Campus Connect student records...',
    'Validating database integrity...',
    'Computing attendance analytics...',
    'Indexing campus event schedules...',
    'Compressing offline sync payload...',
    'Verifying notification queue...',
    'Updating local cache snapshot...',
    'Finalizing background checksums...',
    'Cleanup and synchronization complete.',
  ];

  for (var step = 1; step <= totalSteps; step++) {
    // Perform lightweight CPU work inside the background isolate.
    var checksum = 0;
    for (var j = 0; j < 25000; j++) {
      checksum = (checksum + j * step) % 1000007;
    }

    // Blocking sleep inside the background isolate does NOT block the main UI thread.
    var end = DateTime.now().add(Duration(milliseconds: stepDelayMs));
    while (DateTime.now().isBefore(end)) {
      // Wait cleanly inside this dedicated isolate thread.
    }

    sendPort.send({
      'type': 'progress',
      'step': step,
      'totalSteps': totalSteps,
      'progress': step / totalSteps,
      'message': '$taskName — ${stages[step - 1]} (checksum #$checksum)',
    });
  }

  sendPort.send({'type': 'done'});
}

BackgroundTaskHandle createPlatformBackgroundWorker({
  required String taskName,
  required int stepDelayMs,
  required void Function(BackgroundProgress progress) onProgress,
  required void Function() onComplete,
  required void Function() onCancelled,
}) {
  final receivePort = ReceivePort();
  final handle = _IsolateWorkerHandle(onCancelled);

  receivePort.listen((dynamic message) {
    if (message is Map<String, dynamic>) {
      if (message['type'] == 'progress') {
        onProgress(
          BackgroundProgress(
            step: message['step'] as int,
            totalSteps: message['totalSteps'] as int,
            progress: message['progress'] as double,
            message: message['message'] as String,
            threadLabel: 'Dart Isolate (Background Thread)',
          ),
        );
      } else if (message['type'] == 'done') {
        handle.markFinished();
        onComplete();
      }
    }
  });

  unawaited(
    Isolate.spawn<Map<String, dynamic>>(
      _isolateEntryPoint,
      {
        'sendPort': receivePort.sendPort,
        'taskName': taskName,
        'stepDelayMs': stepDelayMs,
      },
    ).then((isolate) {
      handle.attach(isolate, receivePort);
    }),
  );

  return handle;
}
