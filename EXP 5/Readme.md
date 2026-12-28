# Experiment 5: Multithreading (Campus Connect – Background Isolate Execution)

## Title
Develop an Android application feature that demonstrates multithreading (**Campus Connect Background Task Worker**).

## Aim
To implement true multithreading in **Campus Connect** using Dart `Isolate.spawn` (`ReceivePort` / `SendPort`) on Android/Desktop (with async chunked fallback on Web) so time-consuming background tasks execute without freezing the main UI thread, supporting live progress updates, task cancellation, and completion feedback.

## Technologies Used
- **Framework:** Flutter 3.50.2 (Dart `^3.14.2`)
- **Concurrency:** `dart:isolate` (`Isolate.spawn`, `ReceivePort`, `SendPort`, `Isolate.kill`)
- **UI Components:** `LinearProgressIndicator`, `DropdownButtonFormField`, `ElevatedButton`, live execution log
- **IDE:** Visual Studio Code

## Features
1. **Start Background Task:** Spawns an isolated background worker thread to run multi-step campus synchronization/reporting jobs.
2. **Live Progress Indicator:** Updates progress bar (`0%`–`100%`) and step status messages safely on the main UI thread (`mounted` guard).
3. **Cancel Task:** Immediately terminates the running background `Isolate` (`Isolate.kill(priority: Isolate.immediate)`) and updates UI status.
4. **Non-Freezing UI Verification:** Includes an interactive **UI Thread Responsiveness Check** (`Tap UI` counter) to prove the main UI thread stays responsive while background work runs.
5. **Completion & Log Feedback:** Displays completion SnackBar, green status banner, and timestamped execution logs.

## Installation & Run Commands
```bash
flutter pub get
flutter test
flutter run -d android   # or flutter run -d chrome
```

## Output Screenshots
1. `Output/01_multithreading_initial.png` — Multithreading screen initial state
2. `Output/02_multithreading_running_progress.png` — Background task running (`70%`) while UI tap counter remains responsive
3. `Output/03_multithreading_completed.png` — Task completed (`100%`) with success status & SnackBar
4. `Output/04_multithreading_cancelled.png` — Task cancelled mid-execution (`40%`)

## Result
The Campus Connect **Multithreading** module (Experiment 5) was successfully implemented, integrated alongside Experiments 1–4, tested, and verified.
