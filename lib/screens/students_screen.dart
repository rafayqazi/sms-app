part of '../main.dart';

extension _StudentsScreen on _SchoolDashboardState {
  Widget _buildStudentsPage() {
    final subtitle = widget.store is ApiSchoolStore
        ? '${_schoolNameFromApi ?? 'PHP MySQL API'} · Live student records synced from database.'
        : 'Manage student records and class details.';

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _pageHeading(
          title: 'Students',
          subtitle: subtitle,
          action: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                key: const Key('refresh-students'),
                onPressed: _isLoadingStudents ? null : _loadSavedStudents,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Refresh'),
              ),
              FilledButton.icon(
                key: const Key('add-student'),
                onPressed: _addStudent,
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('Add student'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (_studentsLoadError != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFDECEC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF2C6C6)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: Color(0xFFB53A3A)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Failed to fetch students from API: $_studentsLoadError',
                    style: const TextStyle(color: Color(0xFF7D2222)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        _panel(
          title: _isLoadingStudents
              ? 'Loading students from database...'
              : '${_students.length} enrolled students',
          child: _isLoadingStudents
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              : _students.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.store is ApiSchoolStore
                                ? 'No students found in the PHP MySQL database (database.csv has 0 records).'
                                : 'No students enrolled yet.',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          if (widget.store is ApiSchoolStore) ...[
                            const SizedBox(height: 6),
                            const Text(
                              'Add a student using "Add student" above or in the web panel, then tap Refresh.',
                              style: TextStyle(color: Colors.black54),
                            ),
                          ],
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Student Name')),
                          DataColumn(label: Text('GR No')),
                          DataColumn(label: Text('Father Name')),
                          DataColumn(label: Text('Current Class')),
                          DataColumn(label: Text('Admission Class')),
                          DataColumn(label: Text('Gender')),
                          DataColumn(label: Text('Age')),
                          DataColumn(label: Text('Father Contact')),
                          DataColumn(label: Text('Father CNIC')),
                          DataColumn(label: Text('Group')),
                          DataColumn(label: Text('Status')),
                          DataColumn(label: Text('Actions')),
                        ],
                        rows: _students.map(_studentDataRow).toList(),
                      ),
                    ),
        ),
      ],
    );
  }

  DataRow _studentDataRow(StudentRecord student) {
    String cell(String value) => value.trim().isEmpty ? '-' : value.trim();
    return DataRow(
      key: ValueKey('student-${student.rollNumber}'),
      cells: [
        DataCell(Text(student.name)),
        DataCell(Text(cell(student.grNumber))),
        DataCell(Text(cell(student.fatherName))),
        DataCell(Text(cell(student.grade))),
        DataCell(Text(cell(student.admissionClass))),
        DataCell(Text(cell(student.gender))),
        DataCell(Text(cell(student.age))),
        DataCell(Text(cell(student.fatherContact))),
        DataCell(Text(cell(student.fatherCnic))),
        DataCell(Text(cell(student.studentGroup))),
        DataCell(Text(cell(student.studentStatus))),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: Key('edit-student-${student.grNumber}'),
                tooltip: 'Edit student',
                onPressed: () => _editStudent(student),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                key: Key('promote-student-${student.grNumber}'),
                tooltip: student.studentStatus == 'Alumni'
                    ? 'Already in Alumni'
                    : 'Promote student',
                onPressed: student.studentStatus == 'Alumni'
                    ? null
                    : () => _promoteStudent(student),
                icon: const Icon(Icons.trending_up),
              ),
              IconButton(
                key: Key('delete-student-${student.grNumber}'),
                tooltip: 'Delete student',
                onPressed: () => _deleteStudent(student),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _studentListTile(StudentRecord student) {
    return ListTile(
      key: Key('student-${student.rollNumber}'),
      contentPadding: const EdgeInsets.symmetric(vertical: 3),
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Text(student.name.isEmpty ? '?' : student.name.substring(0, 1)),
      ),
      title: Text(
        student.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${student.grNumber.isNotEmpty ? student.grNumber : student.rollNumber}  ·  ${student.grade}',
      ),
      trailing: Text(
        student.fatherName.isNotEmpty ? student.fatherName : student.guardian,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Colors.black54),
      ),
    );
  }

  Future<void> _editStudent(StudentRecord student) async {
    final updatedStudent = await showDialog<StudentRecord>(
      context: context,
      builder: (_) => AddStudentDialog(
        existingStudents: _students,
        initialStudent: student,
        classOptions: _apiClasses,
      ),
    );
    if (updatedStudent == null || !mounted) return;

    try {
      await widget.store.updateStudent(updatedStudent);
      if (!mounted) return;
      final index = _students.indexWhere(
        (saved) => saved.grNumber == student.grNumber,
      );
      if (index != -1) _replaceStudentAt(index, updatedStudent);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update student: $error')),
      );
    }
  }

  Future<void> _deleteStudent(StudentRecord student) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete student?'),
        content: Text(
          'This will permanently delete ${student.name} (${student.grNumber}).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm-delete-student'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;

    try {
      await widget.store.deleteStudent(student.grNumber);
      if (!mounted) return;
      _removeStudent(student.grNumber);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete student: $error')),
      );
    }
  }

  Future<void> _promoteStudent(StudentRecord student) async {
    final nextGrade = _nextStudentGrade(student.grade);
    if (nextGrade == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No promotion path is defined for ${student.grade}.'),
        ),
      );
      return;
    }
    final isAlumni = nextGrade == 'Alumni';
    final shouldPromote = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isAlumni ? 'Move to Alumni?' : 'Promote student?'),
        content: Text('${student.name}: ${student.grade} → $nextGrade'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm-promote-student'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(isAlumni ? 'Move to Alumni' : 'Promote'),
          ),
        ],
      ),
    );
    if (shouldPromote != true || !mounted) return;

    final promotedStudent = student.copyWith(
      grade: nextGrade,
      studentStatus: isAlumni ? 'Alumni' : student.studentStatus,
    );
    try {
      await widget.store.updateStudent(promotedStudent);
      if (!mounted) return;
      final index = _students.indexWhere(
        (saved) => saved.grNumber == student.grNumber,
      );
      if (index != -1) _replaceStudentAt(index, promotedStudent);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not promote student: $error')),
      );
    }
  }

  String? _nextStudentGrade(String grade) {
    const namedGrades = {
      'nursery': 'KG',
      'kg': 'One',
      'kachi': 'One',
      'katchi': 'One',
      'one': 'Two',
      'two': 'Three',
      'three': 'Four',
      'four': 'Five',
      'five': 'Six',
      'six': 'Seven',
      'seven': 'Eight',
      'eight': 'Nine',
      'nine': 'Ten',
      'ten': 'First Year',
      'first year': 'Second Year',
      'second year': 'Alumni',
    };
    final namedGrade = namedGrades[grade.trim().toLowerCase()];
    if (namedGrade != null) return namedGrade;

    final match = RegExp(
      r'^(\D*?)(10|[1-9])(?!\d)(?:st|nd|rd|th)?(.*)$',
      caseSensitive: false,
    ).firstMatch(grade.trim());
    if (match == null) return null;
    final number = int.parse(match.group(2)!);
    if (number == 10) return 'Alumni';
    return '${match.group(1)}${number + 1}${match.group(3)}';
  }
}
