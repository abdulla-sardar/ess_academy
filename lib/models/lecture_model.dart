class LectureModel {
  final String id;
  final String courseId;
  final String title;
  final String description;
  final String type;
  final String url;
  final String? thumbnail;
  final int? duration;
  final int order;
  final bool isPublished;
  final DateTime? createdAt;

  LectureModel({required this.id, required this.courseId, required this.title, required this.description, required this.type, required this.url, this.thumbnail, this.duration, this.order = 0, this.isPublished = false, this.createdAt});

  factory LectureModel.fromJson(Map<String, dynamic> json) {
    return LectureModel(
      id: json['id'] ?? '', courseId: json['courseId'] ?? '', title: json['title'] ?? '',
      description: json['description'] ?? '', type: json['type'] ?? 'video', url: json['url'] ?? '',
      thumbnail: json['thumbnail'], duration: json['duration'], order: json['order'] ?? 0,
      isPublished: json['isPublished'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'courseId': courseId, 'title': title, 'description': description,
    'type': type, 'url': url, 'thumbnail': thumbnail, 'duration': duration,
    'order': order, 'isPublished': isPublished, 'createdAt': createdAt?.toIso8601String(),
  };

  String get durationFormatted {
    if (duration == null) return '';
    final minutes = duration! ~/ 60;
    final seconds = duration! % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
