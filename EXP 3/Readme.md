# Experiment 3: Develop an Application That Makes Use of Databases (Campus Connect – SQLite CRUD)

## Title
Develop an application that makes use of databases (**Campus Connect – Student & Campus Records SQLite System**).

## Aim
To design and develop a **Flutter** mobile/cross-platform application (**Campus Connect**) integrated with a **SQLite** database (`sqflite`, `sqflite_common_ffi`, `sqflite_common_ffi_web`) to perform complete **CRUD** (Create, Read, Update, Delete) and **Search/Filter** operations on **Student Records** and **Campus Records**.

## Technologies Used
- **Framework:** Flutter 3.50.2 (Dart `^3.14.2`)
- **Database:** SQLite (`campus_connect.db`)
- **Packages:** `sqflite`, `sqflite_common_ffi`, `sqflite_common_ffi_web`, `path`
- **IDE:** Visual Studio Code

## Features
1. **Automatic Cross-Platform SQLite Connection:**
   - Android / iOS via native `sqflite`
   - Windows / macOS / Linux via `sqflite_common_ffi`
   - Chrome / Web via `sqflite_common_ffi_web` (`sqlite3.wasm` + `sqflite_sw.js`)
2. **Student Database Module (`students` table):**
   - Add new student details (`Register No`, `Name`, `Department`, `Year`, `Email`, `Phone`) with form validation.
   - Store and persist records in SQLite (`campus_connect.db`).
   - Display all student records with live record counts and department filter chips (`All`, `CSE`, `ECE`, `IT`, `EEE`, `MECH`).
   - Update existing student details in SQLite.
   - Delete student records with confirmation dialog.
   - Live SQL `LIKE` search across name, register number, department, and email.
3. **Campus Records Database Module (`campus_records` table):**
   - Manage **Event Registrations**, **Lost Items**, and **Found Items** in SQLite with Add, View, Search, Category Filter, Status Update, and Delete operations.
4. **Live Dashboard Database Summary:**
   - Displays live SQLite connection status and real-time row counts (`Students` and `Campus Records`) on the Campus Connect home dashboard.

## Database Schema (`campus_connect.db`)
- **`students`**: `id (PK, AUTOINCREMENT)`, `register_no (UNIQUE)`, `name`, `department`, `year`, `email`, `phone`, `created_at`
- **`campus_records`**: `id (PK, AUTOINCREMENT)`, `category`, `title`, `description`, `student_reg_no`, `status`, `created_at`

## Installation & Setup Commands
```bash
# 1. Install Flutter dependencies
flutter pub get

# 2. (Web only) Ensure sqflite web worker assets exist in web/
dart run sqflite_common_ffi_web:setup
```

## How to Run the Application
```bash
# Run on Google Chrome (Web with sqlite3.wasm)
flutter run -d chrome

# Or run on an Android Emulator / Device
flutter run -d android

# Run automated SQLite CRUD & UI tests
flutter test
```

## Output Screenshots
1. `Output/01_home_dashboard_sqlite_connected.png` — Home Dashboard showing SQLite connection & live counts
2. `Output/02_student_records_list.png` — Student Database records fetched from SQLite
3. `Output/03_add_student_form.png` — Add Student Record form dialog
4. `Output/04_student_added_and_search.png` — Student saved to SQLite & Search query result
5. `Output/05_update_student_dialog.png` — Update Student Record form dialog
6. `Output/06_student_updated_records.png` — Updated Student record persisted in SQLite
7. `Output/07_delete_confirmation.png` — Delete confirmation dialog
8. `Output/08_after_delete_records.png` — Student records list after Delete operation
9. `Output/09_campus_records_sqlite.png` — Campus Records (Event Registration & Lost/Found) SQLite view

## Result
The **Campus Connect** Flutter application integrated with an **SQLite** database was successfully developed, tested (`flutter test` and live Chrome execution), and verified for Create, Read, Update, Delete, and Search operations.
