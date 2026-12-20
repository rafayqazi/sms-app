import 'api_service.dart';
import 'school_store.dart';

class ApiSchoolStore implements SchoolStore {
  ApiSchoolStore({required this.api});

  final SmsApiService api;

  @override
  Future<List<StudentRecord>> loadStudents() async {
    final payload = await api.dashboard();
    final rawStudents = payload['students'];
    if (rawStudents is! List) return const [];
    return rawStudents
        .whereType<Map>()
        .map((row) => _studentFromApi(Map<String, dynamic>.from(row)))
        .toList();
  }

  @override
  Future<void> saveStudents(List<StudentRecord> students) async {}

  @override
  Future<void> addStudent(StudentRecord student) async {
    throw UnsupportedError(
      'Adding students is not implemented by the PHP mobile API.',
    );
  }

  @override
  Future<void> updateStudent(StudentRecord student) async {
    throw UnsupportedError(
      'Editing students is not implemented by the PHP mobile API.',
    );
  }

  @override
  Future<void> deleteStudent(String grNumber) async {
    throw UnsupportedError(
      'Deleting students is not implemented by the PHP mobile API.',
    );
  }

  @override
  Future<void> saveAttendance(String grNumber, bool isPresent) async {
    throw UnsupportedError(
      'Attendance updates are not implemented by the PHP mobile API.',
    );
  }

  StudentRecord _studentFromApi(Map<String, dynamic> row) {
    final id = row['id']?.toString() ?? '';
    final grNumber = _text(row['gr_no']).isNotEmpty
        ? _text(row['gr_no'])
        : (id.isNotEmpty ? 'GR-$id' : '');
    final guardian = _text(row['guardian_name']).isNotEmpty
        ? _text(row['guardian_name'])
        : _text(row['father_name']);
    return StudentRecord(
      name: _text(row['student_name']).isNotEmpty
          ? _text(row['student_name'])
          : _text(row['name']),
      grade: _text(row['current_class']),
      rollNumber: id.isNotEmpty
          ? 'ST-${1000 + (int.tryParse(id) ?? 0)}'
          : grNumber,
      guardian: guardian,
      grNumber: grNumber,
      fatherName: _text(row['father_name']),
      gender: _text(row['gender']).isNotEmpty ? _text(row['gender']) : 'Male',
      dateOfBirth: _text(row['date_of_birth']),
      section: _text(row['section']),
      profileImage: _text(row['profile_image']),
      studentStatus: _text(row['student_status']).isNotEmpty
          ? _text(row['student_status'])
          : 'Active',
      semisCode: _text(row['semis_code']),
      admissionDate: _text(row['admission_date']),
      bFormNo: _text(row['b_form_no']),
      religion: _text(row['religion']),
      bloodGroup: _text(row['blood_group']),
      address: _text(row['address']),
      previousSchool: _text(row['previous_school']),
      fatherCnic: _text(row['father_cnic']),
      fatherContact: _text(row['father_contact']),
      motherName: _text(row['mother_name']),
      guardianName: _text(row['guardian_name']),
      guardianContact: _text(row['guardian_contact']),
      fatherOccupation: _text(row['father_occupation']),
    );
  }

  String _text(dynamic value) => value?.toString() ?? '';
}
