import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/widgets/student_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StudentListPage extends StatefulWidget {

  const StudentListPage({super.key });

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
 
  late var studentManagementProvider;

  @override
  void initState() {
    studentManagementProvider = Provider.of<StudentManagementProvider>(context, listen: false);
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((value){

    });
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }


  void addStudentInTheListAtTheTop(){

    final st =StudentModel(id: 000000, name: "TEST USER", department: "IDK", cgpa: 0.00);
    studentManagementProvider.addStudent(student: st);
    setState(() {});
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        title: Text("Student List"),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: addStudentInTheListAtTheTop,
        backgroundColor: Colors.pink,
        child: Icon(Icons.add , color: Colors.white,),
      ),

      body: Consumer<StudentManagementProvider>(
        builder: (context,studentManagementProvider,_) {
          return ListView.builder(
            padding: EdgeInsets.all(10),
            itemCount: studentManagementProvider.studentList.length,
            itemBuilder: (context, index) {
              return StudentCard(student: studentManagementProvider.studentList[index]);
            },
          );
        }
      ),
    );
  }
}