import 'package:flutter/material.dart';

import 'database/database_helper.dart';
import 'screens/campus_records_page.dart';
import 'screens/multithreading_page.dart';
import 'screens/notification_manager_page.dart';
import 'screens/student_database_page.dart';
import 'services/notification_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  DatabaseHelper.ensureInitialized();
  NotificationService.instance.initialize();
  runApp(const CampusConnect());
}

class CampusConnect extends StatelessWidget {
  const CampusConnect({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Campus Connect',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2457D6),
        scaffoldBackgroundColor: const Color(0xFFF5F7FC),
      ),
      home: const LoginPage(),
    );
  }
}

// LOGIN PAGE - PREMIUM DESIGN

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();

  bool hidePassword = true;
  bool rememberMe = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void login() {
    if (email.text.trim().isEmpty ||
        password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter email and password'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const DashboardPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF071B49),
              Color(0xFF174A9C),
              Color(0xFF397DE0),
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 430,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 35,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 25,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // LOGO

                    Container(
                      height: 85,
                      width: 85,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF1FF),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        size: 55,
                        color: Color(0xFF2457D6),
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'CAMPUS CONNECT',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF12346A),
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Login to access your campus account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // EMAIL FIELD

                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Student Email',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),

                    const SizedBox(height: 9),

                    TextField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'Enter your email',
                        prefixIcon: const Icon(
                          Icons.email_outlined,
                          color: Color(0xFF2457D6),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF3F6FC),
                        contentPadding:
                            const EdgeInsets.symmetric(
                          vertical: 17,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E6F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF2457D6),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // PASSWORD FIELD

                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Password',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),

                    const SizedBox(height: 9),

                    TextField(
                      controller: password,
                      obscureText: hidePassword,
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: Color(0xFF2457D6),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF3F6FC),
                        contentPadding:
                            const EdgeInsets.symmetric(
                          vertical: 17,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E6F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF2457D6),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // REMEMBER ME

                    Row(
                      children: [
                        Checkbox(
                          value: rememberMe,
                          activeColor: const Color(0xFF2457D6),
                          onChanged: (value) {
                            setState(() {
                              rememberMe = value ?? false;
                            });
                          },
                        ),
                        const Flexible(
                          child: Text(
                            'Remember me',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Contact your administrator to reset password.',
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // LOGIN BUTTON

                    SizedBox(
                      width: double.infinity,
                      height: 53,
                      child: ElevatedButton(
                        onPressed: login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color(0xFF2457D6),
                          foregroundColor: Colors.white,
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'LOGIN',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Divider(),

                    const SizedBox(height: 12),

                    const Text(
                      'ONLINE CAMPUS MANAGEMENT SYSTEM',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// MAIN DASHBOARD

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _studentCount = 0;
  int _recordCount = 0;
  bool _dbReady = false;

  final List<ModuleData> modules = const [
    ModuleData(
      'Student Database',
      Icons.storage_rounded,
      Color(0xFF2457D6),
      [],
    ),
    ModuleData(
      'Campus Records DB',
      Icons.folder_shared_rounded,
      Colors.deepPurple,
      [],
    ),
    ModuleData(
      'Notifications (EXP 4)',
      Icons.notifications_active_rounded,
      Colors.indigo,
      [],
    ),
    ModuleData(
      'Multithreading (EXP 5)',
      Icons.memory_rounded,
      Colors.deepOrange,
      [],
    ),
    ModuleData(
      'My Profile',
      Icons.person,
      Colors.blue,
      [
        'View Student Details',
        'Edit Profile',
        'Student ID Card',
        'Change Password',
      ],
    ),
    ModuleData(
      'Attendance',
      Icons.fact_check,
      Colors.green,
      [
        'Daily Attendance',
        'Monthly Attendance Calendar',
        'Subject-Wise Attendance',
        'Attendance Percentage Report',
      ],
    ),
    ModuleData(
      'Timetable',
      Icons.calendar_month,
      Colors.orange,
      [
        "Today's Classes",
        'Weekly Timetable',
        'Faculty Details',
        'Classroom Details',
      ],
    ),
    ModuleData(
      'Announcements',
      Icons.notifications,
      Colors.purple,
      [
        'Latest Notifications',
        'Exam Notifications',
        'Holiday Announcements',
        'Department Notices',
      ],
    ),
    ModuleData(
      'Campus Events',
      Icons.event,
      Colors.teal,
      [
        'Upcoming Events',
        'Event Details',
        'Event Registration',
        'My Registrations',
      ],
    ),
    ModuleData(
      'Lost & Found',
      Icons.search,
      Colors.red,
      [
        'Report Lost Item',
        'Report Found Item',
        'Search Items',
        'My Reports and Status',
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    try {
      final counts = await DatabaseHelper.instance.getSummaryCounts();
      if (!mounted) return;
      setState(() {
        _studentCount = counts['students'] ?? 0;
        _recordCount = counts['records'] ?? 0;
        _dbReady = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _dbReady = false);
    }
  }

  Future<void> _openModule(ModuleData module) async {
    if (module.title == 'Student Database') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const StudentDatabasePage(),
        ),
      );
      await _loadCounts();
      return;
    }

    if (module.title == 'Campus Records DB') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CampusRecordsPage(),
        ),
      );
      await _loadCounts();
      return;
    }

    if (module.title == 'Notifications (EXP 4)') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const NotificationManagerPage(),
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
      }
      return;
    }

    if (module.title == 'Multithreading (EXP 5)') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const MultithreadingPage(),
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
      }
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ModulePage(module: module),
      ),
    );
    await _loadCounts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Campus Connect',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF2457D6),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.logout,
              color: Colors.white,
            ),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Campus Services',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2457D6),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFC5D7FC)),
              ),
              child: Row(
                children: [
                  Icon(
                    _dbReady ? Icons.verified_rounded : Icons.sync,
                    color: const Color(0xFF2457D6),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _dbReady
                          ? 'SQLite Connected • $_studentCount Students • $_recordCount Campus Records'
                          : 'Connecting to SQLite database...',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Color(0xFF12346A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 700;
                  return GridView.builder(
                    itemCount: modules.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isWide ? 4 : 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: isWide ? 1.2 : 1.05,
                    ),
                    itemBuilder: (context, index) {
                      final module = modules[index];

                      return InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => _openModule(module),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withValues(alpha: 0.12),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                module.icon,
                                size: 46,
                                color: module.color,
                              ),
                              const SizedBox(height: 12),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  module.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// MODULE DATA

class ModuleData {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> features;

  const ModuleData(
    this.title,
    this.icon,
    this.color,
    this.features,
  );
}

// FOUR FEATURES INSIDE EACH DASHBOARD

class ModulePage extends StatelessWidget {
  final ModuleData module;

  const ModulePage({
    super.key,
    required this.module,
  });

  String description(String feature) {
    final descriptions = {
      'View Student Details':
          'View your name, register number, department, year and email.',
      'Edit Profile':
          'Update your personal information and contact details.',
      'Student ID Card':
          'View your student identification details.',
      'Change Password':
          'Change your account password.',
      'Daily Attendance':
          'Check your daily present and absent attendance status.',
      'Monthly Attendance Calendar':
          'View your attendance history in a monthly calendar.',
      'Subject-Wise Attendance':
          'Check attendance percentage for each subject.',
      'Attendance Percentage Report':
          'View your overall attendance percentage and report.',
      "Today's Classes":
          'View the classes scheduled for today.',
      'Weekly Timetable':
          'View your weekly class schedule.',
      'Faculty Details':
          'View faculty names and subject information.',
      'Classroom Details':
          'View classroom numbers and locations.',
      'Latest Notifications':
          'Read the latest college notifications.',
      'Exam Notifications':
          'Check examination dates and important updates.',
      'Holiday Announcements':
          'View college holidays and vacation notices.',
      'Department Notices':
          'Read notices published by your department.',
      'Upcoming Events':
          'Explore upcoming college events.',
      'Event Details':
          'View event date, venue and description.',
      'Event Registration':
          'Register to participate in college events.',
      'My Registrations':
          'View your registered college events.',
      'Report Lost Item':
          'Submit details about an item you lost.',
      'Report Found Item':
          'Submit details about an item you found.',
      'Search Items':
          'Search for lost and found items on campus.',
      'My Reports and Status':
          'View your submitted reports and their status.',
    };

    return descriptions[feature] ?? 'View feature information.';
  }

  void openFeature(BuildContext context, String feature) {
    if (feature == 'View Student Details' || feature == 'Edit Profile') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const StudentDatabasePage()),
      );
      return;
    }

    if (feature == 'Event Registration') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CampusRecordsPage(
            initialCategory: 'Event Registration',
            openAddOnStart: true,
          ),
        ),
      );
      return;
    }

    if (feature == 'My Registrations') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CampusRecordsPage(
            initialCategory: 'Event Registration',
          ),
        ),
      );
      return;
    }

    if (feature == 'Report Lost Item') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CampusRecordsPage(
            initialCategory: 'Lost Item',
            openAddOnStart: true,
          ),
        ),
      );
      return;
    }

    if (feature == 'Report Found Item') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CampusRecordsPage(
            initialCategory: 'Found Item',
            openAddOnStart: true,
          ),
        ),
      );
      return;
    }

    if (feature == 'Search Items' || feature == 'My Reports and Status') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CampusRecordsPage(),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(feature),
        content: Text(description(feature)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void showForm(BuildContext context, String feature) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(feature),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: feature == 'Event Registration'
                ? 'Enter event name'
                : 'Enter item name',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) {
                return;
              }

              Navigator.pop(dialogContext);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '$feature submitted: ${controller.text}',
                  ),
                ),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          module.title,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2457D6),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              module.title,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2457D6),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Select a feature to continue',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: module.features.length,
                itemBuilder: (context, index) {
                  final feature = module.features[index];

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 14),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: CircleAvatar(
                        backgroundColor:
                            module.color.withValues(alpha: 0.12),
                        child: Icon(
                          Icons.arrow_forward,
                          color: module.color,
                        ),
                      ),
                      title: Text(
                        feature,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                      ),
                      onTap: () => openFeature(context, feature),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}