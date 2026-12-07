class Task {
  final String title;
  final String lecturer;
  final String course;
  final String duedate;
  final String setdate;
  final String submitted;
  final String marked;
  final int marksavailable;
  final int marksacheived;
  final String visible;
  final String description;
  final String feedback;
  final List<String> materials;
  final bool isPersonal;
  Task({
    required this.title,
    required this.lecturer,
    required this.course,
    required this.duedate,
    required this.setdate,
    required this.submitted,
    required this.marked,
    required this.marksavailable,
    required this.marksacheived,
    required this.visible,
    required this.description,
    required this.feedback,
    required this.materials,
    this.isPersonal = false,
  });
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      title: json['title'] as String,
      lecturer: json['lecturer'] as String,
      course: json['course'] as String,
      duedate: json['duedate'] as String,
      setdate: json['setdate'] as String,
      submitted: json['submitted'] as String,
      marked: json['marked'] as String,
      marksavailable: json['marksavailable'] as int,
      marksacheived: json['marksacheived'] as int,
      visible: json['visible'] as String,
      description: json['description'] as String,
      feedback: json['feedback'] as String,
      materials: List<String>.from(json['materials'] as List),
      isPersonal: json['isPersonal'] == true,
    );
  }
}
