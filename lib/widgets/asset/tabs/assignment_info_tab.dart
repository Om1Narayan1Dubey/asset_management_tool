import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../modules/asset_model.dart';
import '../../../services/providers.dart';

class AssignmentInfoTab extends ConsumerStatefulWidget {
  final AssetMaster? existingAsset;
  const AssignmentInfoTab({super.key, this.existingAsset});

  @override
  ConsumerState<AssignmentInfoTab> createState() => AssignmentInfoTabState();
}

class AssignmentInfoTabState extends ConsumerState<AssignmentInfoTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _assignedToController = TextEditingController();
  final _employeeIdController = TextEditingController();
  final _remarksController = TextEditingController();

  String? _selectedDepartment;
  DateTime? _assignmentDate;
  DateTime? _expectedReturnDate;

  @override
  void initState() {
    super.initState();
    if (widget.existingAsset != null) {
      final e = widget.existingAsset!;
      _assignedToController.text = e.assignedTo;
      _employeeIdController.text = e.employeeId;
      _remarksController.text = e.assignmentRemarks;
      _selectedDepartment =
      e.assignmentDepartment.isEmpty ? null : e.assignmentDepartment;
      _assignmentDate = e.assignmentDate;
      _expectedReturnDate = e.expectedReturnDate;
    }
  }

  @override
  void dispose() {
    _assignedToController.dispose();
    _employeeIdController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  
  Map<String, dynamic> getAssignmentInfoData() {
    return {
      'assignedTo': _assignedToController.text.trim(),
      'employeeId': _employeeIdController.text.trim(),
      'assignmentDepartment': _selectedDepartment ?? '',
      'assignmentDate': _assignmentDate,
      'expectedReturnDate': _expectedReturnDate,
      'assignmentRemarks': _remarksController.text.trim(),
    };
  }

  Future<void> _pickDate({required bool isReturnDate}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
      (isReturnDate ? _expectedReturnDate : _assignmentDate) ??
          DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isReturnDate) {
          _expectedReturnDate = picked;
        } else {
          _assignmentDate = picked;
        }
      });
    }
  }

  Widget _dateField({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white54),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value == null
                  ? label
                  : '${value.day}/${value.month}/${value.year}',
              style: TextStyle(
                color: value == null ? Colors.white70 : Colors.white,
                fontSize: 16,
              ),
            ),
            const Icon(Icons.calendar_today, color: Colors.white70),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final departmentsAsync = ref.watch(departmentsStreamProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'If the asset is assigned',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _assignedToController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Assigned To',
              hintText: 'Enter name manually (no Employee Master yet)',
              hintStyle: TextStyle(color: Colors.white38, fontSize: 12),
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _employeeIdController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Employee ID',
              hintText: 'Enter manually (no Employee Master yet)',
              hintStyle: TextStyle(color: Colors.white38, fontSize: 12),
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),

          departmentsAsync.when(
            loading: () => const CircularProgressIndicator(color: Colors.white),
            error: (e, s) =>
                Text('Error loading departments', style: const TextStyle(color: Colors.red)),
            data: (snapshot) {
              return DropdownButtonFormField<String>(
                initialValue: _selectedDepartment,
                dropdownColor: const Color(0xFF1E3A8A),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Department',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white54),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                items: snapshot.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = data['name'] as String? ?? 'Unnamed';
                  return DropdownMenuItem(value: name, child: Text(name));
                }).toList(),
                onChanged: (value) => setState(() => _selectedDepartment = value),
              );
            },
          ),
          const SizedBox(height: 16),

          _dateField(
            label: 'Assignment Date',
            value: _assignmentDate,
            onTap: () => _pickDate(isReturnDate: false),
          ),
          const SizedBox(height: 16),

          _dateField(
            label: 'Expected Return Date',
            value: _expectedReturnDate,
            onTap: () => _pickDate(isReturnDate: true),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _remarksController,
            style: const TextStyle(color: Colors.white),
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Assignment Remarks',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}