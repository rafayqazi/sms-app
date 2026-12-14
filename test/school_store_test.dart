import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/data/school_store.dart';

void main() {
  test('memory store updates and deletes students by GR number', () async {
    final store = MemorySchoolStore();
    final student = StudentRecord(
      name: 'Noor Hassan',
      grade: 'Grade 8-A',
      rollNumber: 'ST-1007',
      guardian: 'Ali Hassan',
      grNumber: 'GR-1007',
    );
    await store.addStudent(student);

    final updated = student.copyWith(grade: 'Grade 9-A');
    await store.updateStudent(updated);
    expect((await store.loadStudents()).single.grade, 'Grade 9-A');

    await store.deleteStudent(student.grNumber);
    expect(await store.loadStudents(), isEmpty);
    await expectLater(
      store.deleteStudent(student.grNumber),
      throwsA(isA<StateError>()),
    );
  });

  test('Firestore student records preserve student and attendance data', () {
    final student = StudentRecord(
      name: 'Noor Hassan',
      grade: 'Grade 8-A',
      rollNumber: 'ST-1007',
      guardian: 'Ali Hassan',
      grNumber: 'GR-1007',
      fatherName: 'Ali Hassan',
      gender: 'Female',
      dateOfBirth: '2012-04-03',
      section: 'A',
      fatherContact: '03001234567',
      isPresent: false,
    );

    final restored = StudentRecord.fromFirestore(student.toFirestore());

    expect(restored.name, student.name);
    expect(restored.grNumber, student.grNumber);
    expect(restored.rollNumber, student.rollNumber);
    expect(restored.guardian, student.guardian);
    expect(restored.grade, student.grade);
    expect(restored.gender, student.gender);
    expect(restored.dateOfBirth, student.dateOfBirth);
    expect(restored.section, student.section);
    expect(restored.fatherContact, student.fatherContact);
    expect(restored.isPresent, isFalse);
  });
}
