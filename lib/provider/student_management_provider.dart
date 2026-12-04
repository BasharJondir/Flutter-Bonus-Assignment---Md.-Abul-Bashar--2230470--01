import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudentManagementProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<StudentModel> studentList = [];

  CollectionReference<Map<String, dynamic>> get _studentsCollection =>
      _firestore.collection('students');

  // Real-time stream using snapshots()
  Stream<List<StudentModel>> get studentsStream {
    return _studentsCollection.snapshots().map((snapshot) {
      final docs =
          snapshot.docs
              .map(
                (doc) => StudentModel.fromMap(doc.data(), documentId: doc.id),
              )
              .toList();
      studentList = docs;
      return docs;
    });
  }

  // Send data to Firebase Firestore
  Future<void> addStudent({required StudentModel student}) async {
    await _studentsCollection.add(student.toMap());
    notifyListeners();
    print("----------------------------");
    print(student);
    print("----------------------------");
  }

  // Update existing student in Firestore
  Future<void> updateStudent({required StudentModel student}) async {
    if (student.docId == null || student.docId!.isEmpty) return;
    await _studentsCollection.doc(student.docId).update(student.toMap());
    notifyListeners();
  }

  // Delete student from Firestore
  Future<void> deleteStudent({required String docId}) async {
    await _studentsCollection.doc(docId).delete();
    notifyListeners();
  }

  void printStudentList() {
    print(studentList);
  }
}
