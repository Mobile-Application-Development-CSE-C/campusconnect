import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/campus_record.dart';

class CampusRecordsPage extends StatefulWidget {
  final String initialCategory;
  final bool openAddOnStart;

  const CampusRecordsPage({
    super.key,
    this.initialCategory = 'All',
    this.openAddOnStart = false,
  });

  @override
  State<CampusRecordsPage> createState() => _CampusRecordsPageState();
}

class _CampusRecordsPageState extends State<CampusRecordsPage> {
  static const Color _primaryBlue = Color(0xFF2457D6);
  static const List<String> _categories = [
    'All',
    'Event Registration',
    'Lost Item',
    'Found Item',
  ];
  static const List<String> _statuses = [
    'Registered',
    'Open',
    'Resolved',
  ];

  final TextEditingController _searchController = TextEditingController();
  late String _selectedCategory;
  List<CampusRecord> _records = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _loadRecords().then((_) {
      if (widget.openAddOnStart && mounted) {
        _openRecordForm(
          defaultCategory: widget.initialCategory == 'All'
              ? 'Event Registration'
              : widget.initialCategory,
        );
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRecords() async {
    setState(() => _isLoading = true);
    final results = await DatabaseHelper.instance.getCampusRecords(
      query: _searchController.text,
      category: _selectedCategory,
    );
    if (!mounted) return;
    setState(() {
      _records = results;
      _isLoading = false;
    });
  }

  void _showSnack(String message, {Color backgroundColor = _primaryBlue}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openRecordForm({
    CampusRecord? existing,
    String defaultCategory = 'Event Registration',
  }) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: existing?.title ?? '');
    final descController =
        TextEditingController(text: existing?.description ?? '');
    final regController =
        TextEditingController(text: existing?.studentRegNo ?? '');
    String category = existing?.category ?? defaultCategory;
    String status = existing?.status ??
        (category == 'Event Registration' ? 'Registered' : 'Open');

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            existing == null ? 'Add Campus Record' : 'Update Campus Record',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: _categories
                          .where((c) => c != 'All')
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => category = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title / Event / Item Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Enter a title' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: regController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Student Register No',
                        hintText: 'e.g. 24CS401',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Enter student register number'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description / Location',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Enter description'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: _statuses
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => status = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final record = CampusRecord(
                  id: existing?.id,
                  category: category,
                  title: titleController.text.trim(),
                  description: descController.text.trim(),
                  studentRegNo: regController.text.trim().toUpperCase(),
                  status: status,
                  createdAt:
                      existing?.createdAt ?? DateTime.now().toIso8601String(),
                );
                if (existing == null) {
                  await DatabaseHelper.instance.insertCampusRecord(record);
                } else {
                  await DatabaseHelper.instance.updateCampusRecord(record);
                }
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext, true);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryBlue,
                foregroundColor: Colors.white,
              ),
              child: Text(existing == null ? 'Save Record' : 'Update'),
            ),
          ],
        ),
      ),
    );

    titleController.dispose();
    descController.dispose();
    regController.dispose();

    if (saved == true) {
      await _loadRecords();
      _showSnack(
        existing == null
            ? 'Campus record saved to SQLite.'
            : 'Campus record updated in SQLite.',
        backgroundColor: Colors.green.shade700,
      );
    }
  }

  Future<void> _deleteRecord(CampusRecord record) async {
    if (record.id == null) return;
    await DatabaseHelper.instance.deleteCampusRecord(record.id!);
    await _loadRecords();
    _showSnack(
      'Deleted "${record.title}" from SQLite.',
      backgroundColor: Colors.red.shade700,
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Resolved':
      case 'Registered':
        return Colors.green.shade700;
      default:
        return Colors.orange.shade800;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Campus Records (SQLite)',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openRecordForm(),
        backgroundColor: _primaryBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Record'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFC5D7FC)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.dataset_outlined, color: _primaryBlue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Table: campus_records • ${_records.length} record(s) loaded from SQLite',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF12346A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              onChanged: (_) => _loadRecords(),
              decoration: InputDecoration(
                hintText: 'Search events, lost/found items, or register no...',
                prefixIcon: const Icon(Icons.search, color: _primaryBlue),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE0E6F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE0E6F0)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final selected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    selectedColor: _primaryBlue,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedCategory = cat);
                      _loadRecords();
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _records.isEmpty
                      ? const Center(
                          child: Text(
                            'No matching campus records in SQLite.',
                            style: TextStyle(color: Colors.black54),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: _records.length,
                          itemBuilder: (context, index) {
                            final record = _records[index];
                            return Card(
                              color: Colors.white,
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(14),
                                title: Text(
                                  record.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(record.description),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        Chip(
                                          visualDensity: VisualDensity.compact,
                                          label: Text(
                                            record.category,
                                            style: const TextStyle(fontSize: 11),
                                          ),
                                        ),
                                        Chip(
                                          visualDensity: VisualDensity.compact,
                                          label: Text(
                                            'Reg: ${record.studentRegNo}',
                                            style: const TextStyle(fontSize: 11),
                                          ),
                                        ),
                                        Chip(
                                          visualDensity: VisualDensity.compact,
                                          backgroundColor:
                                              _statusColor(record.status)
                                                  .withValues(alpha: 0.12),
                                          label: Text(
                                            record.status,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: _statusColor(record.status),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Edit record',
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        color: _primaryBlue,
                                      ),
                                      onPressed: () =>
                                          _openRecordForm(existing: record),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete record',
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => _deleteRecord(record),
                                    ),
                                  ],
                                ),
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
