part of '../main.dart';

extension _TeachersScreen on _SchoolDashboardState {
  Widget _buildTeachersPage() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _pageHeading(
          title: 'Teachers',
          subtitle: 'Meet the teachers at TaleemHub.',
        ),
        const SizedBox(height: 20),
        _panel(
          title: '${_teachers.length} teaching staff',
          child: Column(
            children: _teachers.map((teacher) {
              return ListTile(
                key: Key('teacher-${teacher.name}'),
                contentPadding: const EdgeInsets.symmetric(vertical: 3),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFEEF0FB),
                  child: Text(teacher.name.substring(0, 1)),
                ),
                title: Text(
                  teacher.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(teacher.email),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF0FB),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    teacher.subject,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
