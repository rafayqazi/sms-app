part of '../main.dart';

extension _AttendanceScreen on _SchoolDashboardState {
  Widget _buildAttendancePage() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _pageHeading(
          title: 'Attendance',
          subtitle: 'Mark students present or absent for today.',
        ),
        const SizedBox(height: 20),
        _panel(
          title: "Today's attendance",
          child: Column(
            children: _students.map((student) {
              return ListTile(
                key: Key('attendance-${student.rollNumber}'),
                contentPadding: const EdgeInsets.symmetric(vertical: 3),
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                  child: Text(student.name.substring(0, 1)),
                ),
                title: Text(
                  student.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('${student.rollNumber}  ·  ${student.grade}'),
                trailing: FilterChip(
                  key: Key('toggle-${student.rollNumber}'),
                  label: Text(student.isPresent ? 'Present' : 'Absent'),
                  selected: student.isPresent,
                  onSelected: (present) => _setAttendance(student, present),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
