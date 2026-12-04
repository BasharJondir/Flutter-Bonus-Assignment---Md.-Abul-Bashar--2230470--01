class StudentModel {
  final String? docId;
  final int id;
  final String name;
  final String department;
  final double cgpa;

  StudentModel({
    this.docId,
    required this.id,
    required this.name,
    required this.department,
    required this.cgpa,
  });

  factory StudentModel.fromMap(Map<String, dynamic> map, {String? documentId}) {
    return StudentModel(
      docId: documentId,
      id: (map['id'] is int)
          ? map['id'] as int
          : int.tryParse(map['id']?.toString() ?? '0') ?? 0,
      name: (map['name'] ?? '') as String,
      department: (map['department'] ?? '') as String,
      cgpa: (map['cgpa'] is num)
          ? (map['cgpa'] as num).toDouble()
          : double.tryParse(map['cgpa']?.toString() ?? '0.0') ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'department': department,
      'cgpa': cgpa,
    };
  }
}