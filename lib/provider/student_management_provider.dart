import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:flutter/material.dart';

class StudentManagementProvider with ChangeNotifier {

  List<StudentModel> studentList = [];

  void addStudent({required StudentModel student}){
    studentList.add(student);
    notifyListeners();
    print("----------------------------");
    print(student);
    print(studentList.length);
    print("----------------------------");
  }

  void printStudentList(){
    print(studentList);
    
  }
}