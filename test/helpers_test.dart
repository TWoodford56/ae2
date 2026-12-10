import 'package:flutter_test/flutter_test.dart';
import 'package:ae2/helpers/helpers.dart';
import 'package:ae2/models/task.dart';

Task createTask(String title, String deadline, String submitted) {
  return Task(
    title: title,
    lecturer: '',
    course: '',
    duedate: deadline,
    setdate: '',
    submitted: submitted,
    marked: 'False',
    marksavailable: 0,
    marksacheived: 0,
    visible: 'True',
    description: '',
    feedback: '',
    materials: [],
    isPersonal: true,
  );
}

String formatDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}

void main() {
  test('Past task is correctly classified as Overdue', () {
    // Arrange
    final helpers = Helpers();

    final pastDate = DateTime.now().subtract(const Duration(days: 7));

    final task = createTask(
      'Complete coursework',
      formatDate(pastDate),
      'False',
    );

    // Act
    final result = helpers.taskSort(task);

    // Assert
    expect(result, 'Overdue');
  });

  test('Submitted task is not classified as Overdue', () {
    // Arrange
    final helpers = Helpers();

    final pastDate = DateTime.now().subtract(const Duration(days: 7));

    final task = createTask(
      'Completed assignment',
      formatDate(pastDate),
      'True',
    );

    // Act
    final result = helpers.taskSort(task);

    // Assert
    expect(result, 'Submitted');
  });

  test('Tasks are sorted from earliest to latest deadline', () {
    // Arrange
    final helpers = Helpers();

    final first = createTask('First task', '15/12/26', 'False');
    final second = createTask('Second task', '20/12/26', 'False');
    final third = createTask('Third task', '05/01/27', 'False');

    final tasks = [third, first, second];

    // Act
    helpers.dateSort(tasks);

    // Assert
    expect(tasks, [first, second, third]);
  });
}
