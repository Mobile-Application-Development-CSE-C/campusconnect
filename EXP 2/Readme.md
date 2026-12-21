# Experiment 2: Campus Connect Multi-Screen Dashboard & Navigation (Flutter)

## Title
Develop a Multi-Screen Mobile Application with Grid Dashboard and Navigation using Flutter.

## Aim
To build the **Campus Connect** services dashboard using `GridView.builder`, custom module cards, and multi-screen navigation (`Navigator.push` / `Navigator.pop`) to view campus service modules and feature details.

## Technologies Used
- **Framework:** Flutter (Dart SDK `^3.14.2`)
- **UI Library:** Material Design (`GridView.builder`, `ListView.builder`, `AlertDialog`, `Navigator`)
- **IDE:** Visual Studio Code

## Features
1. Dashboard displaying Campus Services in a 2-column responsive `GridView`.
2. Dedicated module cards (`My Profile`, `Attendance`, `Timetable`, `Announcements`, `Campus Events`, `Lost & Found`).
3. Navigation from dashboard cards to module feature lists and detail dialogs.
4. Clean back navigation and logout routing.

## How to Run
```bash
flutter pub get
flutter run -d chrome
```

## Output Screenshots
- `Output/01_campus_connect_dashboard.png` — Campus Connect Services Dashboard
- `Output/02_module_features_page.png` — Attendance Module Features list
- `Output/03_feature_dialog_view.png` — Daily Attendance Feature Detail dialog

## Result
The multi-screen Campus Connect dashboard and navigation workflow was implemented and verified successfully.
