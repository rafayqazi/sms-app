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
}
