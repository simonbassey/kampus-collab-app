class FacultyModel {
  final int id;
  final String name;
  final int institutionId;

  FacultyModel({
    required this.id,
    required this.name,
    required this.institutionId,
  });

  factory FacultyModel.fromJson(Map<String, dynamic> json) {
    return FacultyModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? 'Unnamed faculty',
      institutionId: (json['institutionId'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'institutionId': institutionId};
  }
}
