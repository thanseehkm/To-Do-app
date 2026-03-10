class TaskModel {
  String id;
  String title;
  String description;
  bool isDone;
  String createdAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.isDone,
    required this.createdAt,
  });

  // Convert JSON data from Firebase to TaskModel object
  factory TaskModel.fromJson(String id, Map<String, dynamic> json) {
    return TaskModel(
      id: id,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      isDone: json['isDone'] ?? false,
      createdAt: json['createdAt'] ?? '',
    );
  }

  // Convert TaskModel object to JSON to save in Firebase
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'isDone': isDone,
      'createdAt': createdAt,
    };
  }
}
