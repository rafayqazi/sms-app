part of '../main.dart';

extension _StudentsScreen on _SchoolDashboardState {
  Widget _buildStudentsPage() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _pageHeading(
          title: 'Students',
          subtitle: 'Manage student records and class details.',
          action: FilledButton.icon(
            key: const Key('add-student'),
            onPressed: _addStudent,
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('Add student'),
          ),
        ),
        const SizedBox(height: 20),
        _panel(
          title: '${_students.length} enrolled students',
          child: _students.isEmpty
              ? const Text('No students enrolled yet.')
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Name')),
                      DataColumn(label: Text('GR number')),
                      DataColumn(label: Text('Roll number')),
                      DataColumn(label: Text('Class')),
                      DataColumn(label: Text('Section')),
                      DataColumn(label: Text('Guardian')),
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
    return DataRow(
      key: ValueKey('student-${student.rollNumber}'),
      cells: [
        DataCell(Text(student.name)),
        DataCell(Text(student.grNumber)),
        DataCell(Text(student.rollNumber)),
        DataCell(Text(student.grade)),
        DataCell(Text(student.section.isEmpty ? '-' : student.section)),
        DataCell(Text(student.guardian.isEmpty ? '-' : student.guardian)),
        DataCell(Text(student.studentStatus)),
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
        child: Text(student.name.substring(0, 1)),
      ),
      title: Text(
        student.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${student.rollNumber}  ·  ${student.grade}'),
      trailing: Text(
        student.guardian,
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
      'ten': 'Alumni',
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
