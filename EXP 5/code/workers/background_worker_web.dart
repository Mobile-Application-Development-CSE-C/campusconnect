import 'dart:async';

import 'background_worker.dart';

class _WebWorkerHandle implements BackgroundTaskHandle {
  bool cancelled = false;
  final void Function() _onCancelled;

  _WebWorkerHandle(this._onCancelled);

  @override
  void cancel() {
    if (cancelled) return;
    cancelled = true;
    _onCancelled();
  }
}

BackgroundTaskHandle createPlatformBackgroundWorker({
  required String taskName,
  required int stepDelayMs,
  required void Function(BackgroundProgress progress) onProgress,
  required void Function() onComplete,
  required void Function() onCancelled,
}) {
  final handle = _WebWorkerHandle(onCancelled);
  const totalSteps = 10;
  const stages = [
    'Initializing background worker...',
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

  unawaited(() async {
    for (var step = 1; step <= totalSteps; step++) {
      await Future<void>.delayed(Duration(milliseconds: stepDelayMs));
      if (handle.cancelled) return;
      var checksum = 0;
      for (var j = 0; j < 25000; j++) {
        checksum = (checksum + j * step) % 1000007;
      }
      onProgress(
        BackgroundProgress(
          step: step,
          totalSteps: totalSteps,
          progress: step / totalSteps,
          message: '$taskName — ${stages[step - 1]} (checksum #$checksum)',
          threadLabel: 'Async Background Worker',
        ),
      );
    }
    if (!handle.cancelled) {
      onComplete();
    }
  }());

  return handle;
}
