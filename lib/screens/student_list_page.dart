import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/widgets/student_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  late StudentManagementProvider studentManagementProvider;

  @override
  void initState() {
    studentManagementProvider =
        Provider.of<StudentManagementProvider>(context, listen: false);
    super.initState();
  }

  Future<void> addStudentInTheListAtTheTop() async {
    final st = StudentModel(
      id: 000000,
      name: "TEST USER",
      department: "IDK",
      cgpa: 0.00,
    );

    try {
      await studentManagementProvider.addStudent(student: st);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Added to Firebase in real time!")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Future<void> _showUpdateDialog(StudentModel student) async {
    final nameCtrl = TextEditingController(text: student.name);
    final idCtrl = TextEditingController(text: student.id.toString());
    final deptCtrl = TextEditingController(text: student.department);
    final cgpaCtrl = TextEditingController(text: student.cgpa.toString());

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Update Student"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: idCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Student ID"),
              ),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: deptCtrl,
                decoration: const InputDecoration(labelText: "Department"),
              ),
              TextField(
                controller: cgpaCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: "CGPA"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final updated = StudentModel(
                docId: student.docId,
                id: int.tryParse(idCtrl.text.trim()) ?? student.id,
                name: nameCtrl.text.trim(),
                department: deptCtrl.text.trim(),
                cgpa: double.tryParse(cgpaCtrl.text.trim()) ?? student.cgpa,
              );
              await studentManagementProvider.updateStudent(student: updated);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        title: const Text("Student List"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addStudentInTheListAtTheTop,
        backgroundColor: Colors.pink,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<List<StudentModel>>(
        stream: studentManagementProvider.studentsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.pink),
            );
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final students = snapshot.data ?? [];
          if (students.isEmpty) {
            return const Center(child: Text("No students in Firebase yet."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              return Stack(
                alignment: Alignment.centerRight,
                children: [
                  StudentCard(student: student),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showUpdateDialog(student),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: student.docId == null
                            ? null
                            : () => studentManagementProvider.deleteStudent(
                                  docId: student.docId!,
                                ),
                      ),
                    ],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}