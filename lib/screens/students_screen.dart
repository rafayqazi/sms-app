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
          child: Column(children: _students.map(_studentListTile).toList()),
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
}
