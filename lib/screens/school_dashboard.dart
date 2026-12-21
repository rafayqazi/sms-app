part of '../main.dart';

class SchoolDashboard extends StatefulWidget {
  const SchoolDashboard({
    super.key,
    required this.onLogout,
    required this.store,
  });

  final VoidCallback onLogout;
  final SchoolStore store;

  @override
  State<SchoolDashboard> createState() => _SchoolDashboardState();
}

class _SchoolDashboardState extends State<SchoolDashboard> {
  SchoolSection _section = SchoolSection.dashboard;
  String _moduleSearchQuery = '';
  bool _isLoadingStudents = false;
  String? _studentsLoadError;
  String _schoolName = 'your school';
  String _liveLabel = '';
  List<String> _classNames = const [];
  StreamSubscription<SchoolLiveData>? _liveSubscription;

  final Map<SchoolSection, List<SchoolModuleRecord>> _moduleRecords = {
    SchoolSection.fees: [
      SchoolModuleRecord(
        title: 'Ayesha Khan · December tuition',
        description: 'Grade 8-A · Rs. 4,500 due',
        status: 'Due',
      ),
      SchoolModuleRecord(
        title: 'Hamza Ali · December tuition',
        description: 'Grade 7-B · Rs. 4,500 received',
        status: 'Paid',
      ),
      SchoolModuleRecord(
        title: 'Annual activity fee',
        description: 'Grade 8-A · Rs. 1,200 due',
        status: 'Due',
      ),
    ],
    SchoolSection.exams: [
      SchoolModuleRecord(
        title: 'Mid-term examinations',
        description: 'Grades 6–10 · 12–20 January',
        status: 'Scheduled',
      ),
      SchoolModuleRecord(
        title: 'Grade 8 Mathematics',
        description: 'Marks entry · 24 of 30 students',
        status: 'In progress',
      ),
    ],
    SchoolSection.certificates: [
      SchoolModuleRecord(
        title: 'Leaving certificate · ST-1004',
        description: 'Omar Farooq · Ready to prepare',
        status: 'Draft',
      ),
    ],
    SchoolSection.parents: [
      SchoolModuleRecord(
        title: 'Winter break notice',
        description: 'Sent to all parents · 12 December',
        status: 'Sent',
      ),
      SchoolModuleRecord(
        title: 'Ayesha Khan · Parent access',
        description: 'Imran Khan · Fee and result access',
        status: 'Active',
      ),
    ],
    SchoolSection.staff: [
      SchoolModuleRecord(
        title: 'Fatima Noor · Mathematics',
        description: 'Staff ID TCH-108 · Monthly payroll Rs. 65,000',
        status: 'Present',
      ),
      SchoolModuleRecord(
        title: 'Usman Raza · Science',
        description: 'Staff ID TCH-109 · Monthly payroll Rs. 62,000',
        status: 'Present',
      ),
    ],
    SchoolSection.bookBank: [
      SchoolModuleRecord(
        title: 'Grade 8 Mathematics · 32 copies',
        description: '12 issued · 20 in stock',
        status: 'Available',
      ),
      SchoolModuleRecord(
        title: 'Grade 7 Science · 28 copies',
        description: '8 issued · 20 in stock',
        status: 'Available',
      ),
    ],
    SchoolSection.inventory: [
      SchoolModuleRecord(
        title: 'Classroom desks',
        description: 'Furniture · 48 units · Block A',
        status: 'In use',
      ),
      SchoolModuleRecord(
        title: 'Science lab microscopes',
        description: 'Laboratory · 6 units',
        status: 'In use',
      ),
    ],
    SchoolSection.expenses: [
      SchoolModuleRecord(
        title: 'Electricity bill',
        description: 'Utilities · Rs. 18,500 · 10 December',
        status: 'Recorded',
      ),
      SchoolModuleRecord(
        title: 'Classroom supplies',
        description: 'Teaching materials · Rs. 7,200 · 8 December',
        status: 'Recorded',
      ),
    ],
    SchoolSection.reports: [
      SchoolModuleRecord(
        title: 'Attendance summary',
        description: 'Daily and date-range student registers',
        status: 'Ready',
      ),
      SchoolModuleRecord(
        title: 'Fee collection report',
        description: 'Receipts, balances, arrears, and defaulters',
        status: 'Ready',
      ),
      SchoolModuleRecord(
        title: 'Student directory',
        description: 'Class-wise enrollment and student profiles',
        status: 'Ready',
      ),
    ],
    SchoolSection.settings: [
      SchoolModuleRecord(
        title: 'School profile',
        description: 'TaleemHub · Academic year 2026–27',
        status: 'Configured',
      ),
      SchoolModuleRecord(
        title: 'Backup & restore',
        description: 'Create a local demo backup or review recovery options',
        status: 'Available',
      ),
      SchoolModuleRecord(
        title: 'Access & security',
        description: 'Role-based navigation for the demo interface',
        status: 'Demo mode',
      ),
    ],
  };

  final List<StudentRecord> _students = [
    StudentRecord(
      name: 'Ayesha Khan',
      grade: 'Grade 8-A',
      rollNumber: 'ST-1001',
      guardian: 'Imran Khan',
      grNumber: 'GR-1001',
      fatherName: 'Imran Khan',
    ),
    StudentRecord(
      name: 'Hamza Ali',
      grade: 'Grade 7-B',
      rollNumber: 'ST-1002',
      guardian: 'Sana Ali',
      grNumber: 'GR-1002',
      fatherName: 'Sana Ali',
    ),
    StudentRecord(
      name: 'Zara Ahmed',
      grade: 'Grade 9-A',
      rollNumber: 'ST-1003',
      guardian: 'Bilal Ahmed',
      grNumber: 'GR-1003',
      fatherName: 'Bilal Ahmed',
    ),
    StudentRecord(
      name: 'Omar Farooq',
      grade: 'Grade 6-C',
      rollNumber: 'ST-1004',
      guardian: 'Nadia Farooq',
      grNumber: 'GR-1004',
      fatherName: 'Nadia Farooq',
    ),
    StudentRecord(
      name: 'Mina Tariq',
      grade: 'Grade 8-B',
      rollNumber: 'ST-1005',
      guardian: 'Tariq Mahmood',
      grNumber: 'GR-1005',
      fatherName: 'Tariq Mahmood',
    ),
    StudentRecord(
      name: 'Daniyal Shah',
      grade: 'Grade 10-A',
      rollNumber: 'ST-1006',
      guardian: 'Farah Shah',
      grNumber: 'GR-1006',
      fatherName: 'Farah Shah',
    ),
  ];

  @override
  void initState() {
    super.initState();
    final store = widget.store;
    if (store is SupabaseSchoolStore) {
      _liveSubscription = store.updates.listen((data) {
        if (!mounted) return;
        _showLiveData(data);
      });
    }
    _loadSavedStudents();
  }

  @override
  void dispose() {
    _liveSubscription?.cancel();
    super.dispose();
  }

  bool get _usesSupabase => widget.store is SupabaseSchoolStore;

  void _showLiveData(SchoolLiveData data) {
    final parents = <SchoolModuleRecord>[];
    final seenGuardians = <String>{};
    for (final student in data.students) {
      final guardian = student.fatherName.trim();
      if (guardian.isEmpty || !seenGuardians.add(guardian.toLowerCase())) {
        continue;
      }
      parents.add(
        SchoolModuleRecord(
          title: guardian,
          description:
              '${student.name} · ${student.grade.isEmpty ? 'class not set' : student.grade} · ${student.fatherContact.isEmpty ? 'no contact' : student.fatherContact}',
          status: 'Guardian',
        ),
      );
      if (parents.length == 12) break;
    }
    if (parents.isEmpty) {
      parents.add(
        SchoolModuleRecord(
          title: 'No guardian contacts in Supabase',
          description: 'Parent names will appear from the student register.',
          status: 'Empty',
        ),
      );
    }

    setState(() {
      _students
        ..clear()
        ..addAll(data.students);
      _schoolName = data.schoolName.trim().isEmpty
          ? 'your school'
          : data.schoolName.trim();
      _classNames = data.classNames;
      _liveLabel = data.realtimeConnected
          ? 'Live · Supabase'
          : 'Synced · Supabase';
      _isLoadingStudents = false;
      _studentsLoadError = null;
      _teachers = [
        for (final member in data.staff)
          TeacherRecord(
            name: member.title,
            subject: member.status,
            email: member.description,
          ),
      ];
      _moduleRecords[SchoolSection.settings] = [
        SchoolModuleRecord(
          title: _schoolName,
          description: [
            if (data.headmaster.isNotEmpty) 'Head: ${data.headmaster}',
            if (data.address.isNotEmpty) data.address,
            if (data.contact.isNotEmpty) data.contact,
          ].join(' · '),
          status: 'Live',
        ),
        SchoolModuleRecord(
          title: 'SEMIS ${data.semisCode.isEmpty ? 'not set' : data.semisCode}',
          description: '${data.classNames.length} classes in Supabase',
          status: 'Synced',
        ),
      ];
      _moduleRecords[SchoolSection.bookBank] = [
        for (final book in data.books)
          SchoolModuleRecord(
            title: book.title,
            description: book.description,
            status: book.status,
          ),
      ];
      _moduleRecords[SchoolSection.parents] = parents;
      _moduleRecords[SchoolSection.staff] = [
        for (final member in data.staff)
          SchoolModuleRecord(
            title: member.title,
            description: member.description,
            status: member.status,
          ),
      ];
      _moduleRecords[SchoolSection.reports] = [
        SchoolModuleRecord(
          title: 'Student directory',
          description: '${data.students.length} students in Supabase',
          status: 'Live',
        ),
        SchoolModuleRecord(
          title: 'Attendance summary',
          description: data.attendanceDate.isEmpty
              ? 'No attendance dates stored yet'
              : 'Latest attendance date ${data.attendanceDate}',
          status: 'Live',
        ),
        SchoolModuleRecord(
          title: 'Classes',
          description: data.classNames.isEmpty
              ? 'No classes stored yet'
              : data.classNames.join(', '),
          status: 'Live',
        ),
      ];
      for (final section in [
        SchoolSection.fees,
        SchoolSection.exams,
        SchoolSection.certificates,
        SchoolSection.inventory,
        SchoolSection.expenses,
      ]) {
        final key = switch (section) {
          SchoolSection.fees => 'fees',
          SchoolSection.exams => 'exams',
          SchoolSection.certificates => 'certificates',
          SchoolSection.inventory => 'inventory',
          SchoolSection.expenses => 'expenses',
          _ => '',
        };
        final records = data.moduleRecords[key] ?? const <SchoolLiveRecord>[];
        _moduleRecords[section] = [
          for (final record in records)
            SchoolModuleRecord(
              id: record.id,
              title: record.title,
              description: record.description,
              status: record.status,
            ),
        ];
      }
    });
  }

  Future<void> _loadSavedStudents() async {
    if (mounted) {
      setState(() {
        _isLoadingStudents = true;
        _studentsLoadError = null;
        if (_usesSupabase) _students.clear();
      });
    }
    try {
      final savedStudents = await widget.store.loadStudents();
      if (_usesSupabase) {
        final latest = (widget.store as SupabaseSchoolStore).latest;
        if (latest != null && mounted) _showLiveData(latest);
        return;
      }
      if (savedStudents.isEmpty) {
        await widget.store.saveStudents(_students);
      } else {
        _students
          ..clear()
          ..addAll(savedStudents);
      }
      if (mounted) {
        setState(() {
          _isLoadingStudents = false;
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingStudents = false;
        _studentsLoadError = error.toString();
        _liveLabel = _usesSupabase ? 'Offline · Supabase' : _liveLabel;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load student data: $error')),
      );
    }
  }

  List<TeacherRecord> _teachers = const [
    TeacherRecord(
      name: 'Fatima Noor',
      subject: 'Mathematics',
      email: 'fatima.noor@horizon.edu',
    ),
    TeacherRecord(
      name: 'Usman Raza',
      subject: 'Science',
      email: 'usman.raza@horizon.edu',
    ),
    TeacherRecord(
      name: 'Sara Malik',
      subject: 'English',
      email: 'sara.malik@horizon.edu',
    ),
    TeacherRecord(
      name: 'Ahmed Iqbal',
      subject: 'Computer Studies',
      email: 'ahmed.iqbal@horizon.edu',
    ),
  ];

  int get _presentCount =>
      _students.where((student) => student.isPresent).length;

  void _replaceStudentAt(int index, StudentRecord student) {
    setState(() => _students[index] = student);
  }

  void _removeStudent(String grNumber) {
    setState(() {
      _students.removeWhere((student) => student.grNumber == grNumber);
    });
  }

  String get _sectionTitle => switch (_section) {
    SchoolSection.dashboard => 'Dashboard',
    SchoolSection.students => 'Students',
    SchoolSection.teachers => 'Teachers',
    SchoolSection.attendance => 'Attendance',
    _ => _moduleTitles[_section]!,
  };

  void _selectSection(SchoolSection section) {
    setState(() => _section = section);
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  Future<void> _addStudent() async {
    final student = await showDialog<StudentRecord>(
      context: context,
      builder: (_) =>
          AddStudentDialog(
            existingStudents: _students,
            classOptions: _classNames,
          ),
    );

    if (student == null || !mounted) return;
    final savedStudent = StudentRecord(
      name: student.name,
      grade: student.grade,
      admissionClass: student.admissionClass,
      guardian: student.guardian,
      rollNumber: 'ST-${1001 + _students.length}',
      grNumber: student.grNumber,
      fatherName: student.fatherName,
      gender: student.gender,
      dateOfBirth: student.dateOfBirth,
      section: student.section,
      profileImage: student.profileImage,
      studentStatus: student.studentStatus,
      semisCode: student.semisCode,
      admissionDate: student.admissionDate,
      bFormNo: student.bFormNo,
      religion: student.religion,
      bloodGroup: student.bloodGroup,
      address: student.address,
      district: student.district,
      taluka: student.taluka,
      schoolName: student.schoolName,
      previousSchool: student.previousSchool,
      fatherCnic: student.fatherCnic,
      fatherContact: student.fatherContact,
      motherName: student.motherName,
      guardianName: student.guardianName,
      guardianContact: student.guardianContact,
      fatherOccupation: student.fatherOccupation,
      caste: student.caste,
      placeOfBirth: student.placeOfBirth,
      studentGroup: student.studentGroup,
    );
    try {
      await widget.store.addStudent(savedStudent);
      if (!mounted) return;
      if (_usesSupabase) return;
      setState(() => _students.add(savedStudent));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save student: $error')));
    }
  }

  Future<void> _setAttendance(StudentRecord student, bool isPresent) async {
    try {
      await widget.store.saveAttendance(student.grNumber, isPresent);
      if (!mounted || _usesSupabase) return;
      setState(() => student.isPresent = isPresent);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save attendance: $error')),
      );
    }
  }

  void _updateModuleSearch(String query) {
    setState(() => _moduleSearchQuery = query);
  }

  Future<void> _toggleModuleRecordStatus(
    SchoolSection section,
    SchoolModuleRecord record,
  ) async {
    final nextStatus = section == SchoolSection.fees
        ? (record.status == 'Due' ? 'Paid' : 'Due')
        : (record.status == 'Available' ? 'Issued' : 'Available');

    if (widget.store is SupabaseSchoolStore &&
        (section == SchoolSection.fees || section == SchoolSection.bookBank)) {
      try {
        if (section == SchoolSection.fees && record.id != 0) {
          await (widget.store as SupabaseSchoolStore).updateModuleRecord(
            id: record.id,
            status: nextStatus,
          );
        } else {
          setState(() => record.status = nextStatus);
        }
        return;
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update status: $error')),
        );
        return;
      }
    }

    setState(() {
      record.status = nextStatus;
    });
  }

  @override
  Widget build(BuildContext context) {
    final wideLayout = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      drawer: wideLayout ? null : Drawer(child: _buildNavigation()),
      body: SafeArea(
        child: Row(
          children: [
            if (wideLayout) SizedBox(width: 256, child: _buildNavigation()),
            Expanded(
              child: Column(
                children: [
                  _buildTopBar(wideLayout),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: _buildSectionContent(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigation() {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 28, 16, 28),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(Icons.school_rounded, color: colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TaleemHub',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'SCHOOL PORTAL',
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(letterSpacing: 1, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 16, 10),
            child: Text(
              'MAIN MENU',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: Colors.black45, letterSpacing: 1.2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final section in SchoolSection.values)
                    _buildNavigationItem(section),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Material(
            color: Colors.transparent,
            child: ListTile(
              key: const Key('school-logout'),
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Log out'),
              onTap: widget.onLogout,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildNavigationItem(SchoolSection section) {
    final selected = _section == section;
    final (label, icon) = switch (section) {
      SchoolSection.dashboard => ('Dashboard', Icons.space_dashboard_rounded),
      SchoolSection.students => ('Students', Icons.groups_rounded),
      SchoolSection.teachers => ('Teachers', Icons.co_present_rounded),
      SchoolSection.attendance => ('Attendance', Icons.fact_check_rounded),
      SchoolSection.fees => ('Fees & billing', Icons.account_balance_wallet),
      SchoolSection.exams => ('Exams & results', Icons.assignment_rounded),
      SchoolSection.certificates => ('Certificates', Icons.workspace_premium),
      SchoolSection.parents => ('Parent portal', Icons.family_restroom),
      SchoolSection.staff => ('Staff & payroll', Icons.badge_rounded),
      SchoolSection.bookBank => ('Book bank', Icons.menu_book_rounded),
      SchoolSection.inventory => ('Inventory', Icons.inventory_2_rounded),
      SchoolSection.expenses => ('Expenses', Icons.receipt_long_rounded),
      SchoolSection.reports => ('Reports', Icons.bar_chart_rounded),
      SchoolSection.settings => ('Settings & backup', Icons.settings_rounded),
      SchoolSection.assistant => ('School assistant', Icons.auto_awesome),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          key: Key('nav-${section.name}'),
          selected: selected,
          selectedColor: Theme.of(context).colorScheme.primary,
          selectedTileColor: Theme.of(context).colorScheme.primaryContainer
              .withValues(alpha: 0.65),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          leading: Icon(icon),
          title: Text(label),
          onTap: () => _selectSection(section),
        ),
      ),
    );
  }

  Widget _buildTopBar(bool wideLayout) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE9EDEF))),
      ),
      child: Row(
        children: [
          if (!wideLayout)
            Builder(
              builder: (drawerContext) => IconButton(
                key: const Key('school-menu'),
                tooltip: 'Open navigation menu',
                onPressed: () => Scaffold.of(drawerContext).openDrawer(),
                icon: const Icon(Icons.menu_rounded),
              ),
            ),
          Expanded(
            child: Text(
              _sectionTitle,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const Icon(Icons.calendar_today_outlined, size: 18),
          const SizedBox(width: 8),
          Text(
            'Today',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Colors.black54),
          ),
          const SizedBox(width: 18),
          CircleAvatar(
            radius: 17,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              'A',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionContent() {
    return switch (_section) {
      SchoolSection.dashboard => _buildDashboard(),
      SchoolSection.students => _buildStudentsPage(),
      SchoolSection.teachers => _buildTeachersPage(),
      SchoolSection.attendance => _buildAttendancePage(),
      SchoolSection.fees => _buildFeesScreen(),
      SchoolSection.exams => _buildExamsScreen(),
      SchoolSection.certificates => _buildCertificatesScreen(),
      SchoolSection.parents => _buildParentsScreen(),
      SchoolSection.staff => _buildStaffScreen(),
      SchoolSection.bookBank => _buildBookBankScreen(),
      SchoolSection.inventory => _buildInventoryScreen(),
      SchoolSection.expenses => _buildExpensesScreen(),
      SchoolSection.reports => _buildReportsScreen(),
      SchoolSection.settings => _buildSettingsScreen(),
      SchoolSection.assistant => _buildAssistantScreen(),
    };
  }

  String _primaryActionLabel(SchoolSection section) => switch (section) {
    SchoolSection.fees => 'Record payment',
    SchoolSection.exams => 'Create exam',
    SchoolSection.certificates => 'Prepare certificate',
    SchoolSection.parents => 'Send notice',
    SchoolSection.staff => 'Add staff record',
    SchoolSection.bookBank => 'Add book stock',
    SchoolSection.inventory => 'Register asset',
    SchoolSection.expenses => 'Record expense',
    SchoolSection.reports => 'Export report',
    SchoolSection.settings => 'Create backup',
    SchoolSection.assistant => 'Ask assistant',
    _ => 'Add record',
  };

  Future<void> _performModuleAction(SchoolSection section) async {
    if (section == SchoolSection.assistant) {
      await _askAssistant();
      return;
    }

    if (section == SchoolSection.reports || section == SchoolSection.settings) {
      final isBackup = section == SchoolSection.settings;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(isBackup ? 'Demo backup' : 'Export report'),
          content: Text(
            isBackup
                ? 'Backup export is not implemented yet, so no backup file was created. Student records remain in the app-private database.'
                : 'Report export is not implemented yet. Module summaries use sample records.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
      return;
    }

    final details = await showDialog<(String, String)>(
      context: context,
      builder: (context) => _ModuleRecordDialog(
        section: section,
        title: _primaryActionLabel(section),
      ),
    );
    if (details == null || !mounted) return;

    if (widget.store is SupabaseSchoolStore) {
      final key = switch (section) {
        SchoolSection.fees => 'fees',
        SchoolSection.exams => 'exams',
        SchoolSection.certificates => 'certificates',
        SchoolSection.inventory => 'inventory',
        SchoolSection.expenses => 'expenses',
        _ => '',
      };
      if (key.isNotEmpty) {
        try {
          await (widget.store as SupabaseSchoolStore).addModuleRecord(
            moduleKey: key,
            title: details.$1,
            description: details.$2,
            status: section == SchoolSection.fees ? 'Paid' : 'Added',
          );
        } catch (error) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save record: $error')),
          );
          return;
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Record saved to Supabase.')),
          );
        }
        return;
      }
    }

    setState(() {
      _moduleRecords.putIfAbsent(section, () => []);
      _moduleRecords[section]!.insert(
        0,
        SchoolModuleRecord(
          title: details.$1,
          description: details.$2,
          status: section == SchoolSection.fees ? 'Paid' : 'Added',
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${_primaryActionLabel(section)} saved in demo.')),
    );
  }

  Future<void> _askAssistant() async {
    final question = await showDialog<String>(
      context: context,
      builder: (_) => const _AssistantQuestionDialog(),
    );
    if (question == null || question.isEmpty || !mounted) return;

    final normalized = question.toLowerCase();
    final answer =
        normalized.contains('attendance') || normalized.contains('present')
        ? '$_presentCount of ${_students.length} students are marked present in today’s sample attendance.'
        : normalized.contains('teacher') || normalized.contains('staff')
        ? 'There are ${_teachers.length} teachers in the sample staff directory.'
        : normalized.contains('fee') ||
              normalized.contains('defaulter') ||
              normalized.contains('due')
        ? '${_moduleRecords[SchoolSection.fees]!.where((record) => record.status == 'Due').length} sample fee records are marked due.'
        : normalized.contains('student') || normalized.contains('admission')
        ? 'The sample register contains ${_students.length} students.'
        : 'I can summarize the sample attendance, fee, staff, and student records. This demo assistant does not access a live school database.';

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assistant response'),
        content: Text(answer),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _answerSuggestedQuestion(String question) async {
    final normalized = question.toLowerCase();
    final answer = normalized.contains('attendance')
        ? '$_presentCount of ${_students.length} students are marked present in today’s sample attendance.'
        : normalized.contains('fee')
        ? '${_moduleRecords[SchoolSection.fees]!.where((record) => record.status == 'Due').length} sample fee records are marked due.'
        : normalized.contains('teacher')
        ? 'There are ${_teachers.length} teachers in the sample staff directory.'
        : 'The sample register contains ${_students.length} students.';
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assistant response'),
        content: Text(answer),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
