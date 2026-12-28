import 'package:flutter/material.dart';

import '../workers/background_worker.dart';

class MultithreadingPage extends StatefulWidget {
  final int stepDelayMs;

  const MultithreadingPage({
    super.key,
    this.stepDelayMs = 450,
  });

  @override
  State<MultithreadingPage> createState() => _MultithreadingPageState();
}

class _MultithreadingPageState extends State<MultithreadingPage> {
  static const Color _primaryBlue = Color(0xFF2457D6);

  static const List<String> _taskPresets = [
    'Sync Student & Campus Records',
    'Generate Attendance Report',
    'Verify SQLite Backup Integrity',
  ];

  String _selectedTask = _taskPresets.first;
  BackgroundTaskHandle? _activeHandle;

  bool _isRunning = false;
  bool _isCompleted = false;
  bool _isCancelled = false;
  double _progress = 0.0;
  int _currentStep = 0;
  int _totalSteps = 10;
  int _uiTapCounter = 0;
  String _threadLabel = 'Main UI Thread (Idle)';
  String _statusMessage = 'Tap "Start Background Task" to run work off the UI thread.';
  final List<String> _logs = [];

  @override
  void dispose() {
    _activeHandle?.cancel();
    super.dispose();
  }

  String _timestamp() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
  }

  void _startBackgroundTask() {
    if (_isRunning) return;

    setState(() {
      _isRunning = true;
      _isCompleted = false;
      _isCancelled = false;
      _progress = 0.0;
      _currentStep = 0;
      _threadLabel = 'Spawning Background Thread...';
      _statusMessage = 'Running "$_selectedTask" in background thread...';
      _logs.insert(0, '[${_timestamp()}] Started "$_selectedTask" on background thread');
    });

    _activeHandle = launchBackgroundWorker(
      taskName: _selectedTask,
      stepDelayMs: widget.stepDelayMs,
      onProgress: (BackgroundProgress update) {
        if (!mounted) return;
        setState(() {
          _currentStep = update.step;
          _totalSteps = update.totalSteps;
          _progress = update.progress;
          _threadLabel = update.threadLabel;
          _statusMessage = 'Step ${update.step}/${update.totalSteps}: ${update.message}';
          _logs.insert(
            0,
            '[${_timestamp()}] Step ${update.step}/${update.totalSteps} (${(update.progress * 100).round()}%) updated on main UI thread',
          );
        });
      },
      onComplete: () {
        if (!mounted) return;
        setState(() {
          _isRunning = false;
          _isCompleted = true;
          _isCancelled = false;
          _progress = 1.0;
          _activeHandle = null;
          _threadLabel = 'Completed • Main UI Thread Free';
          _statusMessage = 'Background task "$_selectedTask" completed successfully!';
          _logs.insert(
            0,
            '[${_timestamp()}] Completed "$_selectedTask" successfully',
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Background task "$_selectedTask" completed!'),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      onCancelled: () {
        if (!mounted) return;
        setState(() {
          _isRunning = false;
          _isCompleted = false;
          _isCancelled = true;
          _activeHandle = null;
          _threadLabel = 'Cancelled • Main UI Thread Free';
          _statusMessage = 'Background task was cancelled by user.';
          _logs.insert(0, '[${_timestamp()}] Task cancelled by user');
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Background task cancelled.'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  void _cancelTask() {
    _activeHandle?.cancel();
  }

  Color _bannerColor() {
    if (_isCompleted) return const Color(0xFFE8F5E9);
    if (_isCancelled) return const Color(0xFFFFEBEE);
    return const Color(0xFFEAF1FF);
  }

  Color _bannerBorderColor() {
    if (_isCompleted) return Colors.green.shade300;
    if (_isCancelled) return Colors.red.shade300;
    return const Color(0xFFC5D7FC);
  }

  Color _bannerTitleColor() {
    if (_isCompleted) return Colors.green.shade900;
    if (_isCancelled) return Colors.red.shade900;
    return const Color(0xFF12346A);
  }

  @override
  Widget build(BuildContext context) {
    final percent = (_progress * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Multithreading (Background Task)',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _bannerColor(),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _bannerBorderColor()),
              ),
              child: Row(
                children: [
                  Icon(
                    _isCompleted
                        ? Icons.check_circle_rounded
                        : _isCancelled
                            ? Icons.cancel_rounded
                            : _isRunning
                                ? Icons.sync_rounded
                                : Icons.memory_rounded,
                    color: _isCompleted
                        ? Colors.green.shade700
                        : _isCancelled
                            ? Colors.red.shade700
                            : _primaryBlue,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _threadLabel,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _bannerTitleColor(),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _statusMessage,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Card(
              color: Colors.white,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Background Task Configuration',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF12346A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedTask,
                      decoration: InputDecoration(
                        labelText: 'Select Campus Background Job',
                        prefixIcon: const Icon(
                          Icons.work_outline_rounded,
                          color: _primaryBlue,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF3F6FC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: _taskPresets
                          .map(
                            (t) => DropdownMenuItem(value: t, child: Text(t)),
                          )
                          .toList(),
                      onChanged: _isRunning
                          ? null
                          : (val) {
                              if (val != null) {
                                setState(() => _selectedTask = val);
                              }
                            },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Task Progress ($_currentStep/$_totalSteps)',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF1FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$percent%',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _primaryBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _progress,
                        minHeight: 12,
                        backgroundColor: const Color(0xFFE0E6F0),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _isCompleted
                              ? Colors.green.shade600
                              : _isCancelled
                                  ? Colors.red.shade600
                                  : _primaryBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed:
                                  _isRunning ? null : _startBackgroundTask,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primaryBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: const Text(
                                'Start Background Task',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: _isRunning ? _cancelTask : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade600,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.stop_rounded),
                            label: const Text(
                              'Cancel Task',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: Colors.white,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFEAF1FF),
                      child: Icon(Icons.touch_app_rounded, color: _primaryBlue),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'UI Thread Responsiveness Check',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF12346A),
                            ),
                          ),
                          Text(
                            'Main UI taps while task runs: $_uiTapCounter',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        setState(() => _uiTapCounter++);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _primaryBlue,
                        side: const BorderSide(color: _primaryBlue),
                      ),
                      child: const Text('Tap UI'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Thread Execution Log (${_logs.length})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF12346A),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: _logs.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(18),
                      child: Center(
                        child: Text(
                          'No thread activity yet.',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _logs.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Text(
                          _logs[index],
                          style: const TextStyle(
                            fontSize: 12,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
