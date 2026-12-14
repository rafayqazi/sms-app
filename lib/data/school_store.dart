import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

class StudentRecord {
  StudentRecord({
    required this.name,
    required this.grade,
    required this.rollNumber,
    required this.guardian,
    required this.grNumber,
    this.fatherName = '',
    this.gender = 'Male',
    this.dateOfBirth = '',
    this.section = '',
    this.profileImage = '',
    this.studentStatus = 'Active',
    this.semisCode = '',
    this.admissionDate = '',
    this.bFormNo = '',
    this.religion = '',
    this.bloodGroup = '',
    this.address = '',
    this.previousSchool = '',
    this.fatherCnic = '',
    this.fatherContact = '',
    this.motherName = '',
    this.guardianName = '',
    this.guardianContact = '',
    this.fatherOccupation = '',
    this.isPresent = true,
  });

  final String name;
  final String grade;
  final String rollNumber;
  final String guardian;
  final String grNumber;
  final String fatherName;
  final String gender;
  final String dateOfBirth;
  final String section;
  final String profileImage;
  final String studentStatus;
  final String semisCode;
  final String admissionDate;
  final String bFormNo;
  final String religion;
  final String bloodGroup;
  final String address;
  final String previousSchool;
  final String fatherCnic;
  final String fatherContact;
  final String motherName;
  final String guardianName;
  final String guardianContact;
  final String fatherOccupation;
  bool isPresent;

  StudentRecord copyWith({String? grade, String? studentStatus}) =>
      StudentRecord(
        name: name,
        grade: grade ?? this.grade,
        rollNumber: rollNumber,
        guardian: guardian,
        grNumber: grNumber,
        fatherName: fatherName,
        gender: gender,
        dateOfBirth: dateOfBirth,
        section: section,
        profileImage: profileImage,
        studentStatus: studentStatus ?? this.studentStatus,
        semisCode: semisCode,
        admissionDate: admissionDate,
        bFormNo: bFormNo,
        religion: religion,
        bloodGroup: bloodGroup,
        address: address,
        previousSchool: previousSchool,
        fatherCnic: fatherCnic,
        fatherContact: fatherContact,
        motherName: motherName,
        guardianName: guardianName,
        guardianContact: guardianContact,
        fatherOccupation: fatherOccupation,
        isPresent: isPresent,
      );

  Map<String, Object?> toDatabaseRow() => {
    'gr_number': grNumber,
    'name': name,
    'father_name': fatherName,
    'gender': gender,
    'date_of_birth': dateOfBirth,
    'current_class': grade,
    'section': section,
    'profile_image': profileImage,
    'student_status': studentStatus,
    'semis_code': semisCode,
    'admission_date': admissionDate,
    'b_form_no': bFormNo,
    'religion': religion,
    'blood_group': bloodGroup,
    'address': address,
    'previous_school': previousSchool,
    'father_cnic': fatherCnic,
    'father_contact': fatherContact,
    'mother_name': motherName,
    'guardian_name': guardianName,
    'guardian_contact': guardianContact,
    'father_occupation': fatherOccupation,
    'is_present': isPresent ? 1 : 0,
  };

  Map<String, dynamic> toFirestore() => {
    'gr_number': grNumber,
    'name': name,
    'father_name': fatherName,
    'gender': gender,
    'date_of_birth': dateOfBirth,
    'current_class': grade,
    'section': section,
    'profile_image': profileImage,
    'student_status': studentStatus,
    'semis_code': semisCode,
    'admission_date': admissionDate,
    'b_form_no': bFormNo,
    'religion': religion,
    'blood_group': bloodGroup,
    'address': address,
    'previous_school': previousSchool,
    'father_cnic': fatherCnic,
    'father_contact': fatherContact,
    'mother_name': motherName,
    'guardian_name': guardianName,
    'guardian_contact': guardianContact,
    'father_occupation': fatherOccupation,
    'is_present': isPresent,
    'guardian': guardian,
    'roll_number': rollNumber,
  };

  factory StudentRecord.fromFirestore(Map<String, dynamic> row) {
    final name = row['name'] as String? ?? '';
    final fatherName = row['father_name'] as String? ?? '';
    final guardianName = row['guardian_name'] as String? ?? '';
    final grNumber = row['gr_number'] as String? ?? '';
    return StudentRecord(
      name: name,
      grade: row['current_class'] as String? ?? '',
      rollNumber: row['roll_number'] as String? ?? grNumber,
      guardian:
          row['guardian'] as String? ??
          (guardianName.isNotEmpty ? guardianName : fatherName),
      grNumber: grNumber,
      fatherName: fatherName,
      gender: row['gender'] as String? ?? 'Male',
      dateOfBirth: row['date_of_birth'] as String? ?? '',
      section: row['section'] as String? ?? '',
      profileImage: row['profile_image'] as String? ?? '',
      studentStatus: row['student_status'] as String? ?? 'Active',
      semisCode: row['semis_code'] as String? ?? '',
      admissionDate: row['admission_date'] as String? ?? '',
      bFormNo: row['b_form_no'] as String? ?? '',
      religion: row['religion'] as String? ?? '',
      bloodGroup: row['blood_group'] as String? ?? '',
      address: row['address'] as String? ?? '',
      previousSchool: row['previous_school'] as String? ?? '',
      fatherCnic: row['father_cnic'] as String? ?? '',
      fatherContact: row['father_contact'] as String? ?? '',
      motherName: row['mother_name'] as String? ?? '',
      guardianName: guardianName,
      guardianContact: row['guardian_contact'] as String? ?? '',
      fatherOccupation: row['father_occupation'] as String? ?? '',
      isPresent: row['is_present'] as bool? ?? true,
    );
  }

  factory StudentRecord.fromDatabaseRow(Map<String, Object?> row) {
    final id = row['id'] as int;
    return StudentRecord(
      name: row['name'] as String,
      grade: row['current_class'] as String,
      rollNumber: 'ST-${1000 + id}',
      guardian: (row['guardian_name'] as String?)?.isNotEmpty == true
          ? row['guardian_name'] as String
          : row['father_name'] as String,
      grNumber: row['gr_number'] as String,
      fatherName: row['father_name'] as String,
      gender: row['gender'] as String,
      dateOfBirth: row['date_of_birth'] as String,
      section: row['section'] as String,
      profileImage: row['profile_image'] as String,
      studentStatus: row['student_status'] as String,
      semisCode: row['semis_code'] as String,
      admissionDate: row['admission_date'] as String,
      bFormNo: row['b_form_no'] as String,
      religion: row['religion'] as String,
      bloodGroup: row['blood_group'] as String,
      address: row['address'] as String,
      previousSchool: row['previous_school'] as String,
      fatherCnic: row['father_cnic'] as String,
      fatherContact: row['father_contact'] as String,
      motherName: row['mother_name'] as String,
      guardianName: row['guardian_name'] as String,
      guardianContact: row['guardian_contact'] as String,
      fatherOccupation: row['father_occupation'] as String,
      isPresent: (row['is_present'] as int) == 1,
    );
  }
}

abstract interface class SchoolStore {
  Future<List<StudentRecord>> loadStudents();
  Future<void> saveStudents(List<StudentRecord> students);
  Future<void> addStudent(StudentRecord student);
  Future<void> updateStudent(StudentRecord student);
  Future<void> deleteStudent(String grNumber);
  Future<void> saveAttendance(String grNumber, bool isPresent);
}

class MemorySchoolStore implements SchoolStore {
  final List<StudentRecord> _students = [];

  @override
  Future<List<StudentRecord>> loadStudents() async => List.of(_students);

  @override
  Future<void> saveStudents(List<StudentRecord> students) async {
    _students
      ..clear()
      ..addAll(students);
  }

  @override
  Future<void> addStudent(StudentRecord student) async {
    if (_students.any((saved) => saved.grNumber == student.grNumber)) {
      throw StateError('GR number already exists.');
    }
    _students.add(student);
  }

  @override
  Future<void> updateStudent(StudentRecord student) async {
    final index = _students.indexWhere(
      (saved) => saved.grNumber == student.grNumber,
    );
    if (index == -1) throw StateError('Student not found.');
    _students[index] = student;
  }

  @override
  Future<void> deleteStudent(String grNumber) async {
    final index = _students.indexWhere(
      (student) => student.grNumber == grNumber,
    );
    if (index == -1) throw StateError('Student not found.');
    _students.removeAt(index);
  }

  @override
  Future<void> saveAttendance(String grNumber, bool isPresent) async {
    final student = _students.firstWhere(
      (record) => record.grNumber == grNumber,
    );
    student.isPresent = isPresent;
  }
}

class SqliteSchoolStore implements SchoolStore {
  Database? _database;

  Future<Database> get _db async {
    if (_database != null) return _database!;
    final databasePath = await getDatabasesPath();
    _database = await openDatabase(
      '$databasePath/taleemhub.db',
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE students (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            gr_number TEXT NOT NULL UNIQUE,
            name TEXT NOT NULL,
            father_name TEXT NOT NULL,
            gender TEXT NOT NULL,
            date_of_birth TEXT NOT NULL,
            current_class TEXT NOT NULL,
            section TEXT NOT NULL DEFAULT '',
            profile_image TEXT NOT NULL DEFAULT '',
            student_status TEXT NOT NULL DEFAULT 'Active',
            semis_code TEXT NOT NULL DEFAULT '',
            admission_date TEXT NOT NULL DEFAULT '',
            b_form_no TEXT NOT NULL DEFAULT '',
            religion TEXT NOT NULL DEFAULT '',
            blood_group TEXT NOT NULL DEFAULT '',
            address TEXT NOT NULL DEFAULT '',
            previous_school TEXT NOT NULL DEFAULT '',
            father_cnic TEXT NOT NULL DEFAULT '',
            father_contact TEXT NOT NULL DEFAULT '',
            mother_name TEXT NOT NULL DEFAULT '',
            guardian_name TEXT NOT NULL DEFAULT '',
            guardian_contact TEXT NOT NULL DEFAULT '',
            father_occupation TEXT NOT NULL DEFAULT '',
            is_present INTEGER NOT NULL DEFAULT 1
          )
        ''');
      },
    );
    return _database!;
  }

  @override
  Future<List<StudentRecord>> loadStudents() async {
    final rows = await (await _db).query('students', orderBy: 'id');
    return rows.map(StudentRecord.fromDatabaseRow).toList();
  }

  @override
  Future<void> saveStudents(List<StudentRecord> students) async {
    final db = await _db;
    await db.transaction((transaction) async {
      for (final student in students) {
        await transaction.insert(
          'students',
          student.toDatabaseRow(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
  }

  @override
  Future<void> addStudent(StudentRecord student) async {
    await (await _db).insert('students', student.toDatabaseRow());
  }

  @override
  Future<void> updateStudent(StudentRecord student) async {
    final updated = await (await _db).update(
      'students',
      student.toDatabaseRow(),
      where: 'gr_number = ?',
      whereArgs: [student.grNumber],
    );
    if (updated == 0) throw StateError('Student not found.');
  }

  @override
  Future<void> deleteStudent(String grNumber) async {
    final deleted = await (await _db).delete(
      'students',
      where: 'gr_number = ?',
      whereArgs: [grNumber],
    );
    if (deleted == 0) throw StateError('Student not found.');
  }

  @override
  Future<void> saveAttendance(String grNumber, bool isPresent) async {
    await (await _db).update(
      'students',
      {'is_present': isPresent ? 1 : 0},
      where: 'gr_number = ?',
      whereArgs: [grNumber],
    );
  }
}

class FirestoreSchoolStore implements SchoolStore {
  FirestoreSchoolStore({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _students =>
      _firestore.collection('students');

  DocumentReference<Map<String, dynamic>> _studentRef(String grNumber) {
    final normalizedGrNumber = grNumber.trim().toLowerCase();
    if (normalizedGrNumber.isEmpty) {
      throw ArgumentError.value(grNumber, 'grNumber', 'Must not be empty.');
    }
    return _students.doc(Uri.encodeComponent(normalizedGrNumber));
  }

  @override
  Future<List<StudentRecord>> loadStudents() async {
    final snapshot = await _students.orderBy('gr_number').get();
    return snapshot.docs
        .map((document) => StudentRecord.fromFirestore(document.data()))
        .toList();
  }

  @override
  Future<void> saveStudents(List<StudentRecord> students) async {
    if (students.isEmpty) return;
    final refs = students
        .map((student) => _studentRef(student.grNumber))
        .toList();
    await _firestore.runTransaction((transaction) async {
      final snapshots = <DocumentSnapshot<Map<String, dynamic>>>[];
      for (final reference in refs) {
        snapshots.add(await transaction.get(reference));
      }
      for (var index = 0; index < students.length; index++) {
        if (!snapshots[index].exists) {
          transaction.set(refs[index], {
            ...students[index].toFirestore(),
            'created_at': FieldValue.serverTimestamp(),
          });
        }
      }
    });
  }

  @override
  Future<void> addStudent(StudentRecord student) async {
    final reference = _studentRef(student.grNumber);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (snapshot.exists) {
        throw StateError('GR number already exists.');
      }
      transaction.set(reference, {
        ...student.toFirestore(),
        'created_at': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> updateStudent(StudentRecord student) async {
    await _studentRef(student.grNumber).update({
      ...student.toFirestore(),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteStudent(String grNumber) async {
    await _studentRef(grNumber).delete();
  }

  @override
  Future<void> saveAttendance(String grNumber, bool isPresent) async {
    await _studentRef(grNumber).update({
      'is_present': isPresent,
      'attendance_updated_at': FieldValue.serverTimestamp(),
    });
  }
}

SchoolStore createDefaultSchoolStore() {
  final supportsFirestore =
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
  if (supportsFirestore && Firebase.apps.isNotEmpty) {
    return FirestoreSchoolStore();
  }
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    return SqliteSchoolStore();
  }
  return MemorySchoolStore();
}
