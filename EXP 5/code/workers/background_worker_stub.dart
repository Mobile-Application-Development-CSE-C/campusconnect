import 'background_worker.dart';

BackgroundTaskHandle createPlatformBackgroundWorker({
  required String taskName,
  required int stepDelayMs,
  required void Function(BackgroundProgress progress) onProgress,
  required void Function() onComplete,
  required void Function() onCancelled,
}) {
  throw UnsupportedError('No background worker available for this platform.');
}
