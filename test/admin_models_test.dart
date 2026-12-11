import 'package:flutter_test/flutter_test.dart';
import 'package:ae2/models/admin_models.dart';

void main() {
  test('Gradebook counts only submissions awaiting marking', () {
    // Arrange
    final gradebook = ClassGradebook(
      assignments: const [
        Assignment(
          id: 'a1',
          classId: 'class1',
          title: 'AE1',
          marksAvailable: 100,
        ),
        Assignment(
          id: 'a2',
          classId: 'class1',
          title: 'AE2',
          marksAvailable: 100,
        ),
      ],
      submissions: const {
        'student1': {
          'a1': Submission(submitted: true, marked: false),
          'a2': Submission(submitted: true, marked: true, marksAchieved: 78),
        },
        'student2': {
          'a1': Submission(submitted: false, marked: false),
          'a2': Submission(submitted: true, marked: false),
        },
      },
    );

    // Act
    final result = gradebook.toMarkCount;

    // Assert
    expect(result, 2);
  });
}
