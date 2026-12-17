
class ReportModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String imageUrl;
  final String location;
  final String status;
  final DateTime createdAt;

  ReportModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.location,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'location': location,
      'status': status,
      'createdAt': createdAt,
    };
  }

  factory ReportModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return ReportModel(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      location: map['location'] ?? '',
      status: map['status'] ?? 'Pending',
      createdAt: (map['createdAt'] as dynamic).toDate(),
    );
  }
}
