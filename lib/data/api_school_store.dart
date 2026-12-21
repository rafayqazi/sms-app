import 'api_service.dart';
import 'school_store.dart';

class ApiSchoolStore implements SchoolStore {
  ApiSchoolStore({required this.api});

  final SmsApiService api;
  List<String> loadedClasses = const [];
  Map<String, dynamic> schoolSettings = const {};

  @override
  Future<List<StudentRecord>> loadStudents() async {
    final payload = await api.students();
    final rawClasses = payload['classes'];
    if (rawClasses is List) {
      loadedClasses = rawClasses
          .whereType<Map>()
          .map((row) => _text(row['class_name']).trim())
          .where((name) => name.isNotEmpty)
          .toList();
    }
    final rawSchool = payload['school'];
    if (rawSchool is Map) {
      schoolSettings = Map<String, dynamic>.from(rawSchool);
    }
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
    await api.addStudent(_studentToApi(student));
  }

  @override
  Future<void> updateStudent(StudentRecord student) async {
    await api.updateStudent(_studentToApi(student));
  }

  @override
  Future<void> deleteStudent(String grNumber) async {
    await api.deleteStudent(grNo: grNumber);
  }

  @override
  Future<void> saveAttendance(String grNumber, bool isPresent) async {
    throw UnsupportedError(
      'Attendance updates are not implemented by the PHP mobile API yet.',
    );
  }

  Map<String, dynamic> _studentToApi(StudentRecord student) {
    return {
      if (student.apiId.isNotEmpty) 'id': student.apiId,
      'gr_no': student.grNumber,
      'student_name': student.name,
      'father_name': student.fatherName,
      'gender': student.gender,
      'date_of_birth': student.dateOfBirth,
      'admission_date': student.admissionDate,
      'admission_class': student.admissionClass.isNotEmpty
          ? student.admissionClass
          : student.grade,
      'current_class': student.grade,
      'b_form_no': student.bFormNo,
      'father_cnic': student.fatherCnic,
      'father_contact': student.fatherContact,
      'district': student.district,
      'taluka': student.taluka,
      'school_name': student.schoolName,
      'semis_code': student.semisCode,
      'is_active': student.isActive,
      'previous_school': student.previousSchool,
      'profile_image': student.profileImage,
      'student_status': student.studentStatus,
      'is_repeater': student.isRepeater,
      'graduation_year': student.graduationYear,
      'last_class': student.lastClass,
      'caste': student.caste,
      'religion': student.religion,
      'place_of_birth': student.placeOfBirth,
      'student_group': student.studentGroup,
    };
  }

  StudentRecord _studentFromApi(Map<String, dynamic> row) {
    final id = _text(row['id']);
    final grNumber = _text(row['gr_no']).isNotEmpty
        ? _text(row['gr_no'])
        : (id.isNotEmpty ? 'GR-$id' : '');
    final fatherName = _text(row['father_name']);
    final guardian = _text(row['guardian_name']).isNotEmpty
        ? _text(row['guardian_name'])
        : fatherName;
    final currentClass = _text(row['current_class']);
    final admissionClass = _text(row['admission_class']);
    return StudentRecord(
      apiId: id,
      name: _text(row['student_name']).isNotEmpty
          ? _text(row['student_name'])
          : _text(row['name']),
      grade: currentClass,
      admissionClass: admissionClass,
      rollNumber: id.isNotEmpty
          ? 'ST-${1000 + (int.tryParse(id) ?? 0)}'
          : grNumber,
      guardian: guardian,
      grNumber: grNumber,
      fatherName: fatherName,
      gender: _text(row['gender']).isNotEmpty ? _text(row['gender']) : 'Male',
      dateOfBirth: _text(row['date_of_birth']),
      age: _text(row['age']),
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
      district: _text(row['district']),
      taluka: _text(row['taluka']),
      schoolName: _text(row['school_name']),
      previousSchool: _text(row['previous_school']),
      fatherCnic: _text(row['father_cnic']),
      fatherContact: _text(row['father_contact']),
      motherName: _text(row['mother_name']),
      guardianName: _text(row['guardian_name']),
      guardianContact: _text(row['guardian_contact']),
      fatherOccupation: _text(row['father_occupation']),
      isActive: _text(row['is_active']).isNotEmpty
          ? _text(row['is_active'])
          : '1',
      isRepeater: _text(row['is_repeater']).isNotEmpty
          ? _text(row['is_repeater'])
          : '0',
      graduationYear: _text(row['graduation_year']),
      lastClass: _text(row['last_class']),
      caste: _text(row['caste']),
      placeOfBirth: _text(row['place_of_birth']),
      studentGroup: _text(row['student_group']),
    );
  }

  String _text(dynamic value) => value?.toString() ?? '';
}
