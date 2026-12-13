part of '../main.dart';

extension _ModuleScreens on _SchoolDashboardState {
  Widget _buildModulePage(SchoolSection section) {
    final records = _moduleRecords[section] ?? const <SchoolModuleRecord>[];
    final visibleRecords = records
        .where(
          (record) =>
              record.title.toLowerCase().contains(
                _moduleSearchQuery.toLowerCase(),
              ) ||
              record.description.toLowerCase().contains(
                _moduleSearchQuery.toLowerCase(),
              ),
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _pageHeading(
          title: _moduleTitles[section]!,
          subtitle: _moduleDescriptions[section]!,
          action: FilledButton.icon(
            key: Key('action-${section.name}'),
            onPressed: () => _performModuleAction(section),
            icon: Icon(
              section == SchoolSection.assistant
                  ? Icons.chat_bubble_outline_rounded
                  : section == SchoolSection.reports
                  ? Icons.download_rounded
                  : section == SchoolSection.settings
                  ? Icons.backup_rounded
                  : Icons.add_rounded,
            ),
            label: Text(_primaryActionLabel(section)),
          ),
        ),
        const SizedBox(height: 20),
        if (section != SchoolSection.assistant)
          _panel(
            title: _moduleSummaryTitle(section, records),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _moduleHighlights(section, records),
            ),
          ),
        const SizedBox(height: 16),
        if (section == SchoolSection.assistant)
          _panel(
            title: 'Try asking',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  [
                    'Show today’s attendance summary',
                    'How many fee records are due?',
                    'How many teachers are listed?',
                    'How many students are enrolled?',
                  ].map((suggestion) {
                    return ActionChip(
                      label: Text(suggestion),
                      onPressed: () => _answerSuggestedQuestion(suggestion),
                    );
                  }).toList(),
            ),
          ),
        if (section != SchoolSection.assistant) ...[
          TextField(
            key: Key('search-${section.name}'),
            decoration: InputDecoration(
              hintText: 'Search ${_moduleTitles[section]!.toLowerCase()}',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: _updateModuleSearch,
          ),
          const SizedBox(height: 16),
          _panel(
            title: 'Records (${visibleRecords.length})',
            child: visibleRecords.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text('No matching records.')),
                  )
                : Column(
                    children: visibleRecords
                        .map((record) => _moduleRecordTile(section, record))
                        .toList(),
                  ),
          ),
          if (section == SchoolSection.settings) ...[
            const SizedBox(height: 16),
            _panel(
              title: 'Demo limitations',
              child: const Text(
                'Records are temporary and reset when the app restarts. '
                'Authentication, encrypted backups, file uploads, and recovery '
                'need a trusted backend before handling real student data.',
              ),
            ),
          ],
        ],
      ],
    );
  }

  String _moduleSummaryTitle(
    SchoolSection section,
    List<SchoolModuleRecord> records,
  ) {
    if (section == SchoolSection.fees) {
      final paid = records.where((record) => record.status == 'Paid').length;
      return '${records.length} fee records · $paid paid';
    }
    if (section == SchoolSection.bookBank) {
      return '${records.length} book stock records';
    }
    if (section == SchoolSection.inventory) {
      return '${records.length} registered assets';
    }
    if (section == SchoolSection.expenses) {
      return '${records.length} expense records';
    }
    if (section == SchoolSection.exams) {
      return '${records.length} exams and assessment records';
    }
    if (section == SchoolSection.certificates) {
      return '${records.length} certificate requests';
    }
    if (section == SchoolSection.parents) {
      return '${records.length} notices and parent records';
    }
    if (section == SchoolSection.staff) {
      return '${records.length} staff and payroll records';
    }
    if (section == SchoolSection.settings) {
      return 'School profile, access, and recovery';
    }
    return '${records.length} available report templates';
  }

  List<Widget> _moduleHighlights(
    SchoolSection section,
    List<SchoolModuleRecord> records,
  ) {
    final dueCount = records.where((record) => record.status == 'Due').length;
    final labels = switch (section) {
      SchoolSection.fees => [
        'Due: $dueCount',
        'Receipts & payment history',
        'Arrears & defaulters',
      ],
      SchoolSection.exams => [
        'Roll slips',
        'Marks & grading',
        'Results & tabulation',
      ],
      SchoolSection.certificates => [
        'Leaving',
        'Character',
        'Testimonial & transfer',
      ],
      SchoolSection.parents => [
        'Parent notices',
        'Academic records',
        'Fee information',
      ],
      SchoolSection.staff => ['Staff directory', 'Attendance', 'Payroll'],
      SchoolSection.bookBank => [
        'Book issues & returns',
        'Class allocation',
        'Stock tracking',
      ],
      SchoolSection.inventory => [
        'Asset categories',
        'Stock tracking',
        'Dead stock',
      ],
      SchoolSection.expenses => [
        'Expense categories',
        'Ledger records',
        'Spending summaries',
      ],
      SchoolSection.reports => [
        'Student reports',
        'Attendance registers',
        'Financial summaries',
      ],
      SchoolSection.settings => [
        'School profile',
        'Role access',
        'Backup & restore',
      ],
      _ => <String>[],
    };
    return labels.map((label) => Chip(label: Text(label))).toList();
  }

  Widget _moduleRecordTile(SchoolSection section, SchoolModuleRecord record) {
    final isDue = record.status == 'Due';
    final canChangeStatus =
        section == SchoolSection.fees || section == SchoolSection.bookBank;

    return ListTile(
      key: Key('record-${section.name}-${record.title}'),
      contentPadding: const EdgeInsets.symmetric(vertical: 3),
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(_moduleIcon(section), size: 20),
      ),
      title: Text(record.title),
      subtitle: Text('${record.description}\n${record.status}'),
      isThreeLine: true,
      trailing: canChangeStatus
          ? TextButton(
              onPressed: () => _toggleModuleRecordStatus(section, record),
              child: Text(
                section == SchoolSection.fees
                    ? isDue
                          ? 'Collect'
                          : 'Refund'
                    : record.status == 'Available'
                    ? 'Issue'
                    : 'Return',
              ),
            )
          : const Icon(Icons.chevron_right_rounded),
      onTap: canChangeStatus
          ? null
          : () => _showModuleRecordDetails(section, record),
    );
  }

  IconData _moduleIcon(SchoolSection section) => switch (section) {
    SchoolSection.fees => Icons.receipt_long_rounded,
    SchoolSection.exams => Icons.assignment_rounded,
    SchoolSection.certificates => Icons.workspace_premium,
    SchoolSection.parents => Icons.campaign_rounded,
    SchoolSection.staff => Icons.badge_rounded,
    SchoolSection.bookBank => Icons.menu_book_rounded,
    SchoolSection.inventory => Icons.inventory_2_rounded,
    SchoolSection.expenses => Icons.payments_rounded,
    SchoolSection.reports => Icons.bar_chart_rounded,
    SchoolSection.settings => Icons.settings_rounded,
    SchoolSection.assistant => Icons.auto_awesome,
    _ => Icons.school_rounded,
  };

  Future<void> _showModuleRecordDetails(
    SchoolSection section,
    SchoolModuleRecord record,
  ) async {
    final title = section == SchoolSection.certificates
        ? 'Certificate preview'
        : section == SchoolSection.exams
        ? 'Exam details'
        : section == SchoolSection.settings
        ? 'Settings'
        : section == SchoolSection.reports
        ? 'Report details'
        : 'Record details';
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(
          '${record.title}\n\n${record.description}\n\nStatus: ${record.status}\n\nThis is sample data. Connect a school database to use this workflow for official records.',
        ),
        actions: [
          if (section == SchoolSection.certificates)
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Printing requires a configured print service.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.print_rounded),
              label: const Text('Print preview'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
