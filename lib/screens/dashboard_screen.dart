part of '../main.dart';

extension _DashboardScreen on _SchoolDashboardState {
  Widget _buildDashboard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 650;
        final columns = compact ? 2 : 4;
        final statCardWidth =
            (constraints.maxWidth - 48 - 14 * (columns - 1)) / columns;
        final statCardHeight = (statCardWidth / (compact ? 1.28 : 1.45))
            .clamp(124.0, 180.0)
            .toDouble();
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _buildWelcomeBanner(),
            const SizedBox(height: 24),
            GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              mainAxisExtent: statCardHeight,
              children: [
                _statCard(
                  'Total students',
                  '${_students.length}',
                  Icons.groups_rounded,
                  const Color(0xFFE9F4F0),
                  const Color(0xFF2E7D68),
                ),
                _statCard(
                  'Teachers',
                  '${_teachers.length}',
                  Icons.co_present_rounded,
                  const Color(0xFFEEF0FB),
                  const Color(0xFF5865A8),
                ),
                _statCard(
                  'Present today',
                  '$_presentCount',
                  Icons.how_to_reg_rounded,
                  const Color(0xFFFFF3DF),
                  const Color(0xFFC17A14),
                ),
                _statCard(
                  'Absent today',
                  '${_students.length - _presentCount}',
                  Icons.person_off_outlined,
                  const Color(0xFFFBEAEA),
                  const Color(0xFFBF5353),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (compact) ...[
              _buildAttendanceOverview(),
              const SizedBox(height: 16),
              _buildTodaySchedule(),
              const SizedBox(height: 16),
              _buildRecentStudents(),
              const SizedBox(height: 16),
              _buildUpcomingEvents(),
            ] else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildAttendanceOverview()),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTodaySchedule()),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: _buildRecentStudents()),
                  const SizedBox(width: 16),
                  Expanded(flex: 2, child: _buildUpcomingEvents()),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildWelcomeBanner() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF2457D6), Color(0xFF6047C7)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF394FB5).withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good morning, Admin 👋',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Here's what's happening at your school today.",
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: Colors.white.withValues(alpha: 0.88)),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'ACADEMIC YEAR 2026–27',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    if (widget.api != null)
                      Container(
                        key: const Key('dashboard-api-status'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              !_apiCheckComplete
                                  ? Icons.sync
                                  : _apiConnected
                                      ? Icons.cloud_done_outlined
                                      : Icons.cloud_off_outlined,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              !_apiCheckComplete
                                  ? 'CHECKING API'
                                  : _apiConnected
                                      ? 'API CONNECTED'
                                      : 'API NOT CONNECTED',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.school_rounded,
            size: 64,
            color: Colors.white.withValues(alpha: 0.18),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color background,
    Color foreground,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 21, color: foreground),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentStudents() {
    return _panel(
      title: 'Recent students',
      action: TextButton(
        onPressed: () => _selectSection(SchoolSection.students),
        child: const Text('View all'),
      ),
      child: Column(children: _students.take(4).map(_studentListTile).toList()),
    );
  }

  Widget _buildAttendanceOverview() {
    final attendancePercent = _students.isEmpty
        ? 0
        : (_presentCount / _students.length * 100).round();

    return _panel(
      title: 'Attendance overview',
      action: TextButton(
        onPressed: () => _selectSection(SchoolSection.attendance),
        child: const Text('Details'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$attendancePercent%',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: const Color(0xFF2457D6),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    'students present today',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: Colors.black54),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _students.isEmpty ? 0 : _presentCount / _students.length,
              minHeight: 10,
              backgroundColor: const Color(0xFFE9EDFF),
              color: const Color(0xFF2457D6),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 18,
            runSpacing: 8,
            children: [
              _legendItem(const Color(0xFF2457D6), 'Present ($_presentCount)'),
              _legendItem(
                const Color(0xFFFFB84D),
                'Absent (${_students.length - _presentCount})',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildTodaySchedule() {
    return _panel(
      title: "Today's schedule",
      action: const Icon(Icons.more_horiz_rounded, color: Colors.black54),
      child: Column(
        children: [
          _scheduleItem(
            '08:30',
            'Morning assembly',
            'School courtyard',
            const Color(0xFF6551C8),
          ),
          _scheduleItem(
            '09:15',
            'Mathematics',
            'Grade 8-A · Room 12',
            const Color(0xFF2457D6),
          ),
          _scheduleItem(
            '10:00',
            'Science lab',
            'Grade 7-B · Lab 2',
            const Color(0xFF11836C),
          ),
        ],
      ),
    );
  }

  Widget _scheduleItem(
    String time,
    String title,
    String subtitle,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              time,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            width: 3,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingEvents() {
    return _panel(
      title: 'Upcoming events',
      child: Column(
        children: [
          _eventItem(
            '18',
            'DEC',
            'Winter break begins',
            const Color(0xFFFFF0D8),
          ),
          _eventItem(
            '22',
            'DEC',
            'Parent-teacher meeting',
            const Color(0xFFE9EDFF),
          ),
          _eventItem('05', 'JAN', 'School reopens', const Color(0xFFE7F5EE)),
        ],
      ),
    );
  }

  Widget _eventItem(String day, String month, String title, Color background) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 2),
      leading: Container(
        width: 45,
        height: 48,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(day, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(month, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
