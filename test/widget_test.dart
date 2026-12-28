import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:online_campus_management/database/database_helper.dart';
import 'package:online_campus_management/main.dart';
import 'package:online_campus_management/models/campus_record.dart';
import 'package:online_campus_management/models/student.dart';
import 'package:online_campus_management/screens/multithreading_page.dart';
import 'package:online_campus_management/screens/notification_manager_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (database, version) async {
          await DatabaseHelper.instance.createTablesForTest(database);
        },
      ),
    );
    DatabaseHelper.instance.useTestDatabase(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('SQLite CRUD operations for students and campus records', () async {
    final initialStudents = await DatabaseHelper.instance.getStudents();
    expect(initialStudents.length, 3);

    // Create
    final newId = await DatabaseHelper.instance.insertStudent(
      Student(
        registerNo: '24IT105',
        name: 'Karthik Raj',
        department: 'IT',
        year: 'II Year',
        email: 'karthik@campusconnect.edu',
        phone: '9988776655',
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    expect(newId, greaterThan(0));

    // Read & Search
    final searched = await DatabaseHelper.instance.getStudents(query: 'Karthik');
    expect(searched.length, 1);
    expect(searched.first.registerNo, '24IT105');

    // Update
    final updatedCount = await DatabaseHelper.instance.updateStudent(
      searched.first.copyWith(department: 'CSE', year: 'III Year'),
    );
    expect(updatedCount, 1);

    final afterUpdate = await DatabaseHelper.instance.getStudents(
      query: '24IT105',
      department: 'CSE',
    );
    expect(afterUpdate.length, 1);
    expect(afterUpdate.first.year, 'III Year');

    // Delete
    final deletedCount = await DatabaseHelper.instance.deleteStudent(newId);
    expect(deletedCount, 1);
    final afterDelete = await DatabaseHelper.instance.getStudents(query: '24IT105');
    expect(afterDelete, isEmpty);

    // CampusRecord CRUD
    final recId = await DatabaseHelper.instance.insertCampusRecord(
      CampusRecord(
        category: 'Lost Item',
        title: 'Lab Record Notebook',
        description: 'Left in CSE Lab 2',
        studentRegNo: '24CS401',
        status: 'Open',
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    expect(recId, greaterThan(0));

    final foundRecords = await DatabaseHelper.instance.getCampusRecords(
      query: 'Notebook',
      category: 'Lost Item',
    );
    expect(foundRecords.length, 1);

    await DatabaseHelper.instance.updateCampusRecord(
      foundRecords.first.copyWith(status: 'Resolved'),
    );
    final updatedRecords =
        await DatabaseHelper.instance.getCampusRecords(query: 'Notebook');
    expect(updatedRecords.first.status, 'Resolved');

    await DatabaseHelper.instance.deleteCampusRecord(recId);
    final counts = await DatabaseHelper.instance.getSummaryCounts();
    expect(counts['students'], 3);
    expect(counts['records'], 3);
  });

  testWidgets('Campus Connect login and SQLite dashboard navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CampusConnect());

    expect(find.text('CAMPUS CONNECT'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).at(0),
      'vijayalakshmi@campusconnect.edu',
    );
    await tester.enterText(find.byType(TextField).at(1), 'campus123');
    await tester.ensureVisible(find.text('LOGIN'));
    await tester.tap(find.text('LOGIN'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();

    expect(find.text('Campus Services'), findsOneWidget);
    expect(find.text('Student Database'), findsOneWidget);
    expect(find.text('Campus Records DB'), findsOneWidget);
    expect(find.text('Notifications (EXP 4)'), findsOneWidget);
    expect(find.text('Multithreading (EXP 5)'), findsOneWidget);

    await tester.tap(find.text('Student Database'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();

    expect(find.text('Student Database (SQLite)'), findsOneWidget);
    expect(find.text('Vijaya Lakshmi'), findsOneWidget);
    expect(find.text('Venkatesh V'), findsOneWidget);

    // Search via UI
    await tester.enterText(find.byType(TextField).first, 'Venkatesh');
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    expect(find.text('Venkatesh V'), findsOneWidget);
    expect(find.text('Vijaya Lakshmi'), findsNothing);
  });

  testWidgets('EXP 4 Notification Manager creates and opens notification',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: NotificationManagerPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notification Manager'), findsOneWidget);
    expect(find.text('Show Notification'), findsOneWidget);

    await tester.ensureVisible(find.text('Show Notification'));
    await tester.tap(find.text('Show Notification'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();

    expect(find.text('Sent Notifications (1)'), findsOneWidget);
    expect(find.text('Tap to Open'), findsOneWidget);

    // Tap OPEN on the SnackBar (or close SnackBar then tap the history card)
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(find.text('Notification Clicked'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Clicked / Opened'), findsOneWidget);
  });

  testWidgets('EXP 5 Multithreading background task runs and cancels cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: MultithreadingPage(stepDelayMs: 30)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Multithreading (Background Task)'), findsOneWidget);
    expect(find.text('Start Background Task'), findsOneWidget);
    expect(find.text('Cancel Task'), findsOneWidget);

    await tester.ensureVisible(find.text('Start Background Task'));
    await tester.tap(find.text('Start Background Task'));
    await tester.pump();

    // Tap UI responsiveness counter while background isolate runs
    await tester.ensureVisible(find.text('Tap UI'));
    await tester.tap(find.text('Tap UI'));
    await tester.pump();
    expect(find.text('Main UI taps while task runs: 1'), findsOneWidget);

    // Wait for fast test background isolate to finish
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 700)));
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Completed • Main UI Thread Free'), findsOneWidget);

    // Also test Cancel Task mid-execution
    await tester.pumpWidget(
      const MaterialApp(home: MultithreadingPage(stepDelayMs: 250)),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Start Background Task'));
    await tester.tap(find.text('Start Background Task'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
    await tester.pump();
    await tester.ensureVisible(find.text('Cancel Task'));
    await tester.tap(find.text('Cancel Task'));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled • Main UI Thread Free'), findsOneWidget);
  });
}
