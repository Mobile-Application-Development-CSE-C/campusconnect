# Experiment 4: Notification Manager (Campus Connect – Android Notifications)

## Title
Develop an Android application feature using Notification Manager (**Campus Connect Notification Manager**).

## Aim
To design and implement an Android **Notification Manager** module inside **Campus Connect** using `flutter_local_notifications` with Android 8.0+ Notification Channels, Android 13+ (`POST_NOTIFICATIONS`) runtime permission handling, custom title/message/app icon (`@mipmap/ic_launcher`), notification click handling, and in-app status feedback.

## Technologies Used
- **Framework:** Flutter 3.50.2 (Dart `^3.14.2`)
- **Plugin:** `flutter_local_notifications: ^23.2.0`
- **Android APIs:** `NotificationChannel` (Android 8.0+), `POST_NOTIFICATIONS` (Android 13+), Core Library Desugaring (`desugar_jdk_libs:2.1.4`)
- **IDE:** Visual Studio Code

## Features
1. **Notification Channel (Android 8.0+):** Registers `campus_connect_alerts` (`Importance.high`, sound & vibration enabled).
2. **Android 13+ Runtime Permission:** Explicitly requests `POST_NOTIFICATIONS` permission in `AndroidManifest.xml` and via `requestNotificationsPermission()`.
3. **Interactive Notification Form:** Customize notification **Title** and **Message**, and click **Show Notification** to dispatch a notification with `@mipmap/ic_launcher`.
4. **Notification Click Handling:** `onDidReceiveNotificationResponse` and interactive history cards open a **Notification Clicked** detail dialog displaying the title, message, channel, and payload.
5. **In-App Status & History:** Displays SnackBar confirmation and a live list of sent notifications.

## Installation & Run Commands
```bash
flutter pub get
flutter test
flutter run -d android   # or flutter run -d chrome
```

## Output Screenshots
1. `Output/01_dashboard_with_exp4_exp5.png` — Campus Connect Dashboard with Notifications (EXP 4) and Multithreading (EXP 5)
2. `Output/02_notification_manager_initial.png` — Notification Manager screen
3. `Output/03_notification_sent_success.png` — Notification displayed with success SnackBar & history list
4. `Output/04_notification_clicked_dialog.png` — Notification click action handler dialog

## Result
The Campus Connect **Notification Manager** module (Experiment 4) was successfully implemented, integrated into the existing application, tested, and verified.
