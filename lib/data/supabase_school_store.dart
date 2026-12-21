import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'csv_table.dart';
import 'school_store.dart';

class SchoolLiveData {
  const SchoolLiveData({
    required this.students,
    required this.schoolName,
    required this.address,
    required this.contact,
    required this.headmaster,
    required this.semisCode,
    required this.classNames,
    required this.attendanceDate,
    required this.books,
    required this.staff,
    required this.moduleRecords,
    required this.realtimeConnected,
  });

  final List<StudentRecord> students;
  final String schoolName;
  final String address;
  final String contact;
  final String headmaster;
  final String semisCode;
  final List<String> classNames;
  final String attendanceDate;
  final List<SchoolLiveRecord> books;
  final List<SchoolLiveRecord> staff;
  final Map<String, List<SchoolLiveRecord>> moduleRecords;
  final bool realtimeConnected;
}

class SchoolLiveRecord {
  const SchoolLiveRecord({
    this.id = 0,
    required this.title,
    required this.description,
    required this.status,
  });

  final int id;
  final String title;
  final String description;
  final String status;
}

class SupabaseSchoolStore implements SchoolStore {
  SupabaseSchoolStore(this._client);

  final SupabaseClient _client;
  final _updates = StreamController<SchoolLiveData>.broadcast();
  RealtimeChannel? _channel;
  Timer? _debounce;
  DateTime _muteRealtimeUntil = DateTime.fromMillisecondsSinceEpoch(0);
  var _realtimeConnected = false;
  var _refreshing = false;
  var _refreshQueued = false;

  CsvTable _studentsTable = CsvTable(const [], const []);
  CsvTable _attendanceTable = CsvTable(const [], const []);
  CsvTable _classesTable = CsvTable(const [], const []);
  CsvTable _settingsTable = CsvTable(const [], const []);
  CsvTable _rolesTable = CsvTable(const [], const []);
  CsvTable _booksTable = CsvTable(const [], const []);
  CsvTable _issuedTable = CsvTable(const [], const []);
  CsvTable _issuedHistoryTable = CsvTable(const [], const []);
  SchoolLiveData? _latest;

  Stream<SchoolLiveData> get updates => _updates.stream;
  SchoolLiveData? get latest => _latest;

  void ensureListening() {
    if (_channel != null) return;
    _channel = _client
        .channel('sms-csv-datasets')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'sms_csv_datasets',
          callback: (_) {
            if (DateTime.now().isBefore(_muteRealtimeUntil)) return;
            _debounce?.cancel();
            _debounce = Timer(const Duration(milliseconds: 400), () {
              refresh(notify: true);
            });
          },
        )
        .subscribe((status, _) {
          final connected = status == RealtimeSubscribeStatus.subscribed;
          if (connected == _realtimeConnected) return;
          _realtimeConnected = connected;
          final latest = _latest;
          if (latest != null && !_updates.isClosed) {
            final next = _copy(latest, realtimeConnected: connected);
            _latest = next;
            _updates.add(next);
          }
        });
  }

  Future<void> dispose() async {
    _debounce?.cancel();
    final channel = _channel;
    _channel = null;
    if (channel != null) await _client.removeChannel(channel);
    await _updates.close();
  }

  @override
  Future<List<StudentRecord>> loadStudents() async {
    ensureListening();
    final data = await refresh(notify: false);
    return List<StudentRecord>.of(data.students);
  }

  Future<SchoolLiveData> refresh({required bool notify}) async {
    if (_refreshing) {
      _refreshQueued = true;
      final latest = _latest;
      if (latest != null) return latest;
    }
    _refreshing = true;
    try {
      final rows = await _client
          .from('sms_csv_datasets')
          .select('dataset_name, contents');
      final byName = <String, String>{};
      for (final row in rows) {
        byName['${row['dataset_name']}'] = '${row['contents'] ?? ''}';
      }
      final moduleRows = await _client
          .from('sms_app_modules')
          .select('id,module_key,title,description,status')
          .order('sort_order', ascending: false)
          .order('id', ascending: false);
      final moduleRecords = <String, List<SchoolLiveRecord>>{};
      for (final row in moduleRows) {
        final key = '${row['module_key'] ?? ''}';
        if (key.isEmpty) continue;
        moduleRecords.putIfAbsent(key, () => <SchoolLiveRecord>[]).add(
          SchoolLiveRecord(
            id: row['id'] is int
                ? row['id'] as int
                : int.tryParse('${row['id']}') ?? 0,
            title: '${row['title'] ?? ''}',
            description: '${row['description'] ?? ''}',
            status: '${row['status'] ?? 'Added'}',
          ),
        );
      }
      _studentsTable = CsvTable.parse(byName['database.csv'] ?? '');
      _attendanceTable = CsvTable.parse(byName['attendance.csv'] ?? '');
      _classesTable = CsvTable.parse(byName['classes.csv'] ?? '');
      _settingsTable = CsvTable.parse(byName['settings.csv'] ?? '');
      _rolesTable = CsvTable.parse(byName['user_roles.csv'] ?? '');
      _booksTable = CsvTable.parse(byName['books_inventory.csv'] ?? '');
      _issuedTable = CsvTable.parse(byName['books_issued.csv'] ?? '');
      _issuedHistoryTable = CsvTable.parse(
        byName['books_issued_backup_20260119_233629.csv'] ?? '',
      );
      final data = _build(moduleRecords);
      _latest = data;
      if (notify && !_updates.isClosed) _updates.add(data);
      return data;
    } finally {
      _refreshing = false;
      if (_refreshQueued) {
        _refreshQueued = false;
        await refresh(notify: true);
      }
    }
  }

  SchoolLiveData _build(
    Map<String, List<SchoolLiveRecord>> moduleRecords,
  ) {
    final settings = _settingsTable.rows.isEmpty
        ? const <String, String>{}
        : _settingsTable.rows.first;
    final attendanceDate = _latestAttendanceDate();
    final presentIds = <String>{};
    final absentIds = <String>{};
    for (final row in _attendanceTable.rows) {
      if ((row['date'] ?? '') != attendanceDate) continue;
      final studentId = row['student_id'] ?? '';
      if (studentId.isEmpty) continue;
      if ((row['status'] ?? '').toUpperCase() == 'P') {
        presentIds.add(studentId);
      } else {
        absentIds.add(studentId);
      }
    }

    final students = <StudentRecord>[];
    for (final row in _studentsTable.rows) {
      final id = row['id'] ?? '';
      final name = (row['student_name'] ?? '').trim();
      if (id.isEmpty || name.isEmpty) continue;
      final father = row['father_name'] ?? '';
      final marked = presentIds.contains(id) || absentIds.contains(id);
      final status = (row['student_status'] ?? '').trim();
      students.add(
        StudentRecord(
          name: name,
          grade: row['current_class'] ?? '',
          rollNumber: 'ST-$id',
          guardian: father,
          grNumber: (row['gr_no'] ?? '').trim().isEmpty ? id : row['gr_no']!,
          fatherName: father,
          gender: row['gender'] ?? '',
          dateOfBirth: row['date_of_birth'] ?? '',
          profileImage: row['profile_image'] ?? '',
          studentStatus: status.isEmpty
              ? ((row['is_active'] ?? '') == '0' ? 'Inactive' : 'Active')
              : status,
          semisCode: row['semis_code'] ?? '',
          admissionDate: row['admission_date'] ?? '',
          bFormNo: row['b_form_no'] ?? '',
          religion: row['religion'] ?? '',
          address: row['district'] ?? '',
          previousSchool: row['previous_school'] ?? '',
          fatherCnic: row['father_cnic'] ?? '',
          fatherContact: row['father_contact'] ?? '',
          apiId: id,
          admissionClass: row['admission_class'] ?? '',
          age: row['age'] ?? '',
          district: row['district'] ?? '',
          taluka: row['taluka'] ?? '',
          schoolName: row['school_name'] ?? '',
          isActive: row['is_active'] ?? '1',
          isRepeater: row['is_repeater'] ?? '0',
          graduationYear: row['graduation_year'] ?? '',
          lastClass: row['last_class'] ?? '',
          caste: row['caste'] ?? '',
          placeOfBirth: row['place_of_birth'] ?? '',
          studentGroup: row['student_group'] ?? '',
          isPresent: presentIds.contains(id),
          attendanceMarked: marked,
        ),
      );
    }

    final classNames = <String>[];
    for (final row in _classesTable.rows) {
      final name = (row['class_name'] ?? '').trim();
      if (name.isNotEmpty && !classNames.contains(name)) classNames.add(name);
    }

    return SchoolLiveData(
      students: students,
      schoolName: settings['school_name'] ?? '',
      address: _firstNonEmpty(settings, const [
        'school_address',
        'address',
        'address_tagline',
      ]),
      contact: settings['school_contact'] ?? '',
      headmaster: settings['headmaster_name'] ?? '',
      semisCode: settings['semis_code'] ?? '',
      classNames: classNames,
      attendanceDate: attendanceDate,
      books: _bookRecords(),
      staff: _staffRecords(),
      moduleRecords: moduleRecords,
      realtimeConnected: _realtimeConnected,
    );
  }

  List<SchoolLiveRecord> _bookRecords() {
    final records = <SchoolLiveRecord>[];
    for (final row in _booksTable.rows) {
      final name = (row['name'] ?? '').trim();
      if (name.isEmpty) continue;
      records.add(
        SchoolLiveRecord(
          title: name,
          description:
              '${row['subject'] ?? 'Book'} · class ${row['class'] ?? '-'} · ${row['qty_available'] ?? '0'} available of ${row['qty_total'] ?? '0'}',
          status: (row['status'] ?? 'In stock').trim().isEmpty
              ? 'In stock'
              : row['status']!,
        ),
      );
    }
    for (final row in _issuedTable.rows) {
      records.add(
        SchoolLiveRecord(
          title: 'Issued book ${row['book_id'] ?? ''}',
          description:
              '${row['recipient_type'] ?? 'Student'} ${row['recipient_id'] ?? ''} · issued ${row['issue_date'] ?? ''}',
          status: (row['status'] ?? 'Issued').trim().isEmpty
              ? 'Issued'
              : row['status']!,
        ),
      );
    }
    if (records.isEmpty) {
      for (final row in _issuedHistoryTable.rows) {
        records.add(
          SchoolLiveRecord(
            title: 'Past issue ${row['book_id'] ?? ''}',
            description:
                'Student ${row['student_id'] ?? ''} · ${row['issue_date'] ?? ''} to ${row['return_date'] ?? ''}',
            status: (row['status'] ?? 'Returned').trim().isEmpty
                ? 'Returned'
                : row['status']!,
          ),
        );
      }
    }
    if (records.isEmpty) {
      records.add(
        const SchoolLiveRecord(
          title: 'No books in Supabase yet',
          description: 'books_inventory.csv and books_issued.csv are empty.',
          status: 'Empty',
        ),
      );
    }
    return records;
  }

  List<SchoolLiveRecord> _staffRecords() {
    final records = <SchoolLiveRecord>[];
    for (final row in _rolesTable.rows) {
      final username = (row['username'] ?? '').trim();
      if (username.isEmpty) continue;
      records.add(
        SchoolLiveRecord(
          title: username,
          description: 'Role ${row['role'] ?? 'Staff'} · teacher id ${row['teacher_id'] ?? '0'}',
          status: row['role'] ?? 'Staff',
        ),
      );
    }
    return records;
  }

  String _latestAttendanceDate() {
    var latest = '';
    for (final row in _attendanceTable.rows) {
      final date = row['date'] ?? '';
      if (date.compareTo(latest) > 0) latest = date;
    }
    return latest;
  }

  @override
  Future<void> saveStudents(List<StudentRecord> students) async {}

  @override
  Future<void> addStudent(StudentRecord student) async {
    if (_studentsTable.rows.any(
      (row) => (row['gr_no'] ?? '') == student.grNumber && student.grNumber.isNotEmpty,
    )) {
      throw StateError('GR number already exists.');
    }
    final nextId = _nextId(_studentsTable);
    final row = _studentRow(student, id: '$nextId');
    _studentsTable.rows.add(row);
    await _write('database.csv', _studentsTable);
  }

  @override
  Future<void> updateStudent(StudentRecord student) async {
    final index = _studentsTable.rows.indexWhere(
      (row) =>
          row['id'] == student.apiId ||
          ((row['gr_no'] ?? '') == student.grNumber && student.grNumber.isNotEmpty),
    );
    if (index == -1) throw StateError('Student not found.');
    final existing = _studentsTable.rows[index];
    _studentsTable.rows[index] = _studentRow(
      student,
      id: existing['id'] ?? student.apiId,
    );
    await _write('database.csv', _studentsTable);
  }

  @override
  Future<void> deleteStudent(String grNumber) async {
    final before = _studentsTable.rows.length;
    _studentsTable.rows.removeWhere(
      (row) => (row['gr_no'] ?? '') == grNumber || row['id'] == grNumber,
    );
    if (_studentsTable.rows.length == before) {
      throw StateError('Student not found.');
    }
    await _write('database.csv', _studentsTable);
  }

  @override
  Future<void> saveAttendance(String grNumber, bool isPresent) async {
    final student = _studentsTable.rows.cast<Map<String, String>?>().firstWhere(
      (row) => (row?['gr_no'] ?? '') == grNumber || row?['id'] == grNumber,
      orElse: () => null,
    );
    if (student == null) throw StateError('Student not found.');
    final today = _today();
    final studentId = student['id'] ?? '';
    final existing = _attendanceTable.rows.indexWhere(
      (row) => row['date'] == today && row['student_id'] == studentId,
    );
    final record = <String, String>{
      'date': today,
      'class': student['current_class'] ?? '',
      'student_id': studentId,
      'status': isPresent ? 'P' : 'A',
      'created_at': DateTime.now().toIso8601String(),
    };
    if (_attendanceTable.headers.isEmpty) {
      _attendanceTable = CsvTable(
        const ['date', 'class', 'student_id', 'status', 'created_at'],
        [record],
      );
    } else if (existing == -1) {
      _attendanceTable.rows.add(record);
    } else {
      _attendanceTable.rows[existing] = record;
    }
    await _write('attendance.csv', _attendanceTable);
  }

  Future<void> addModuleRecord({
    required String moduleKey,
    required String title,
    required String description,
    required String status,
  }) async {
    await _client.from('sms_app_modules').insert({
      'module_key': moduleKey,
      'title': title,
      'description': description,
      'status': status,
    });
    await refresh(notify: true);
  }

  Future<void> updateModuleRecord({
    required int id,
    String? title,
    String? description,
    String? status,
  }) async {
    final values = <String, Object>{
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    if (title != null) values['title'] = title;
    if (description != null) values['description'] = description;
    if (status != null) values['status'] = status;
    await _client
        .from('sms_app_modules')
        .update(values)
        .eq('id', id);
    await refresh(notify: true);
  }

  Future<void> deleteModuleRecord(int id) async {
    await _client
        .from('sms_app_modules')
        .delete()
        .eq('id', id);
    await refresh(notify: true);
  }

  Map<String, String> _studentRow(StudentRecord student, {required String id}) {
    final row = _studentsTable.rows.cast<Map<String, String>?>().firstWhere(
      (existing) => existing?['id'] == id,
      orElse: () => null,
    );
    final next = <String, String>{...?row};
    void setField(String key, String value) {
      if (_studentsTable.headers.contains(key)) next[key] = value;
    }

    if (_studentsTable.headers.isEmpty) {
      _studentsTable = CsvTable(const [
        'id',
        'gr_no',
        'student_name',
        'father_name',
        'gender',
        'date_of_birth',
        'admission_date',
        'admission_class',
        'current_class',
        'age',
        'b_form_no',
        'father_cnic',
        'father_contact',
        'district',
        'taluka',
        'school_name',
        'semis_code',
        'is_active',
        'profile_image',
        'previous_school',
        'student_status',
        'is_repeater',
        'graduation_year',
        'last_class',
        'caste',
        'religion',
        'place_of_birth',
        'student_group',
      ], _studentsTable.rows);
    }
    setField('id', id);
    setField('gr_no', student.grNumber);
    setField('student_name', student.name);
    setField('father_name', student.fatherName);
    setField('gender', student.gender);
    setField('date_of_birth', student.dateOfBirth);
    setField('admission_date', student.admissionDate);
    setField('admission_class', student.admissionClass);
    setField('current_class', student.grade);
    setField('age', student.age);
    setField('b_form_no', student.bFormNo);
    setField('father_cnic', student.fatherCnic);
    setField('father_contact', student.fatherContact);
    setField('district', student.district);
    setField('taluka', student.taluka);
    setField('school_name', student.schoolName);
    setField('semis_code', student.semisCode);
    setField('is_active', student.isActive);
    setField('profile_image', student.profileImage);
    setField('previous_school', student.previousSchool);
    setField('student_status', student.studentStatus);
    setField('is_repeater', student.isRepeater);
    setField('graduation_year', student.graduationYear);
    setField('last_class', student.lastClass);
    setField('caste', student.caste);
    setField('religion', student.religion);
    setField('place_of_birth', student.placeOfBirth);
    setField('student_group', student.studentGroup);
    return next;
  }

  Future<void> _write(String datasetName, CsvTable table) async {
    _muteRealtimeUntil = DateTime.now().add(const Duration(seconds: 2));
    await _client.from('sms_csv_datasets').update({
      'contents': table.encode(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('dataset_name', datasetName);
    await refresh(notify: true);
  }

  int _nextId(CsvTable table) {
    var maxId = 0;
    for (final row in table.rows) {
      final id = int.tryParse(row['id'] ?? '') ?? 0;
      if (id > maxId) maxId = id;
    }
    return maxId + 1;
  }

  String _today() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${now.year}-${two(now.month)}-${two(now.day)}';
  }

  String _firstNonEmpty(Map<String, String> row, List<String> keys) {
    for (final key in keys) {
      final value = (row[key] ?? '').trim();
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  SchoolLiveData _copy(SchoolLiveData data, {required bool realtimeConnected}) {
    return SchoolLiveData(
      students: data.students,
      schoolName: data.schoolName,
      address: data.address,
      contact: data.contact,
      headmaster: data.headmaster,
      semisCode: data.semisCode,
      classNames: data.classNames,
      attendanceDate: data.attendanceDate,
      books: data.books,
      staff: data.staff,
      moduleRecords: data.moduleRecords,
      realtimeConnected: realtimeConnected,
    );
  }
}
