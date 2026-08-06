class CourseModel {
  final String id;
  final String title;
  final String description;
  final String subject;
  final String teacherId;
  final String teacherName;
  final String? thumbnail;
  final int lecturesCount;
  final int quizzesCount;
  final int studentsCount;
  final bool isPublished;
  final DateTime? createdAt;

  CourseModel({required this.id, required this.title, required this.description, required this.subject, required this.teacherId, required this.teacherName, this.thumbnail, this.lecturesCount = 0, this.quizzesCount = 0, this.studentsCount = 0, this.isPublished = false, this.createdAt});

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] ?? '', title: json['title'] ?? '', description: json['description'] ?? '',
      subject: json['subject'] ?? '', teacherId: json['teacherId'] ?? '', teacherName: json['teacherName'] ?? '',
      thumbnail: json['thumbnail'], lecturesCount: json['lecturesCount'] ?? 0,
      quizzesCount: json['quizzesCount'] ?? 0, studentsCount: json['studentsCount'] ?? 0,
      isPublished: json['isPublished'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'description': description, 'subject': subject,
    'teacherId': teacherId, 'teacherName': teacherName, 'thumbnail': thumbnail,
    'lecturesCount': lecturesCount, 'quizzesCount': quizzesCount, 'studentsCount': studentsCount,
    'isPublished': isPublished, 'createdAt': createdAt?.toIso8601String(),
  };
}
