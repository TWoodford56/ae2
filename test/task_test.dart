import 'package:flutter_test/flutter_test.dart';
import 'package:ae2/models/task.dart';

void main() {
  test('Task.fromJson correctly converts Firebase assignment data', () {
    // Arrange
    final json = {
      'title': 'Software Engineering AE2',
      'course': 'Software Engineering',
      'duedate': '11/12/26',
      'submitted': true,
      'marked': true,
      'marksAvailable': 100,
      'marksAchieved': 78,
      'visible': false,
      'feedback': 'Good work',
      'materials': ['assignment.pdf'],
      'isPersonal': false,
    };

    // Act
    final task = Task.fromJson(json, id: 'assignment1');

    // Assert
    expect(task.id, 'assignment1');
    expect(task.title, 'Software Engineering AE2');
    expect(task.course, 'Software Engineering');
    expect(task.duedate, '11/12/26');
    expect(task.submitted, 'True');
    expect(task.marked, 'True');
    expect(task.marksavailable, 100);
    expect(task.marksacheived, 78);
    expect(task.visible, 'False');
    expect(task.feedback, 'Good work');
    expect(task.materials, ['assignment.pdf']);
    expect(task.isPersonal, false);
  });

  test('Personal task is correctly converted into JSON for storage', () {
    // Arrange
    final task = Task(
      title: 'Revision plan',
      lecturer: '',
      course: 'Software Engineering',
      duedate: '15/12/26',
      setdate: '10/12/26',
      submitted: 'False',
      marked: 'False',
      marksavailable: 0,
      marksacheived: 0,
      visible: 'True',
      description: 'Revise lecture notes',
      feedback: '',
      materials: [],
      isPersonal: true,
    );

    // Act
    final result = task.toJson();

    // Assert
    expect(result['title'], 'Revision plan');
    expect(result['course'], 'Software Engineering');
    expect(result['duedate'], '15/12/26');
    expect(result['setdate'], '10/12/26');
    expect(result['description'], 'Revise lecture notes');
    expect(result['submitted'], false);
    expect(result['marked'], false);
    expect(result['visible'], true);
    expect(result['isPersonal'], true);
  });
}
