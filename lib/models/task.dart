class Task {
  final String? id;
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
  final String? classId;
  Task({
    this.id,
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
    this.classId,
  });

  factory Task.fromJson(Map<String, dynamic> json, {String? id}) {
    // the db sometimes has real bools and sometimes 'True'/'False' strings
    String flag(dynamic v, String fallback) {
      if (v is bool) return v ? 'True' : 'False';
      if (v is String) return v;
      return fallback;
    }

    return Task(
      id: id,
      title: json['title'] as String? ?? '',
      lecturer: json['lecturer'] as String? ?? '',
      course: json['course'] as String? ?? '',
      duedate: json['duedate'] as String? ?? '',
      setdate: json['setdate'] as String? ?? '',
      submitted: flag(json['submitted'], 'False'),
      marked: flag(json['marked'], 'False'),
      // field names differ between old and new records so check both spellings
      marksavailable:
          ((json['marksavailable'] ?? json['marksAvailable']) as num?)
              ?.toInt() ??
          0,
      marksacheived:
          ((json['marksAchieved'] ?? json['marksacheived']) as num?)?.toInt() ??
          0,
      visible: flag(json['visible'], 'True'),
      description: json['description'] as String? ?? '',
      feedback: json['feedback'] as String? ?? '',
      materials: List<String>.from(json['materials'] as List? ?? const []),
      isPersonal: json['isPersonal'] == true,
      classId: json['classId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'lecturer': lecturer,
    'course': course,
    'duedate': duedate,
    'setdate': setdate,
    'submitted': submitted == 'True',
    'marked': marked == 'True',
    'marksavailable': marksavailable,
    'marksAchieved': marksacheived,
    'visible': visible == 'True',
    'description': description,
    'feedback': feedback,
    'materials': materials,
    'isPersonal': isPersonal,
    if (classId != null) 'classId': classId,
  };

  Task copyWith({String? id, String? submitted}) => Task(
    id: id ?? this.id,
    title: title,
    lecturer: lecturer,
    course: course,
    duedate: duedate,
    setdate: setdate,
    submitted: submitted ?? this.submitted,
    marked: marked,
    marksavailable: marksavailable,
    marksacheived: marksacheived,
    visible: visible,
    description: description,
    feedback: feedback,
    materials: materials,
    isPersonal: isPersonal,
    classId: classId,
  );

  // tasks without an id (not saved yet) are only equal to themselves
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Task && id != null && other.id == id);

  @override
  int get hashCode => id?.hashCode ?? identityHashCode(this);
}
