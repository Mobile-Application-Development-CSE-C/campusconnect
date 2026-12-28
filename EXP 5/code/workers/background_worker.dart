import 'background_worker_stub.dart'
    if (dart.library.io) 'background_worker_io.dart'
    if (dart.library.js_interop) 'background_worker_web.dart';

class BackgroundProgress {
  final int step;
  final int totalSteps;
  final double progress;
  final String message;
  final String threadLabel;

  const BackgroundProgress({
    required this.step,
    required this.totalSteps,
    required this.progress,
    required this.message,
    required this.threadLabel,
  });
}

abstract class BackgroundTaskHandle {
  void cancel();
}

BackgroundTaskHandle launchBackgroundWorker({
  required String taskName,
  int stepDelayMs = 450,
  required void Function(BackgroundProgress progress) onProgress,
  required void Function() onComplete,
  required void Function() onCancelled,
}) {
  return createPlatformBackgroundWorker(
    taskName: taskName,
    stepDelayMs: stepDelayMs,
    onProgress: onProgress,
    onComplete: onComplete,
    onCancelled: onCancelled,
  );
}
