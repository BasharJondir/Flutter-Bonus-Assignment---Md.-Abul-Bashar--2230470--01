import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/screens/add_students_page.dart';
import 'package:aut_cse464_class_project/widgets/student_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FirebaseStudentStreamPage extends StatelessWidget {
  const FirebaseStudentStreamPage({super.key});

  Future<void> _showUpdateDialog(
    BuildContext context,
    StudentManagementProvider provider,
    StudentModel student,
  ) async {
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
                decoration: const InputDecoration(labelText: "Student Name"),
              ),
              TextField(
                controller: cgpaCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: "Student CGPA"),
              ),
              TextField(
                controller: deptCtrl,
                decoration: const InputDecoration(labelText: "Student Info"),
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
              await provider.updateStudent(student: updated);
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
    final provider =
        Provider.of<StudentManagementProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Firebase Live Students"),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AddStudentsPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<StudentModel>>(
        stream: provider.studentsStream,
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
            return const Center(child: Text("No students in Firebase yet"));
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
                        onPressed: () =>
                            _showUpdateDialog(context, provider, student),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: student.docId == null
                            ? null
                            : () => provider.deleteStudent(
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