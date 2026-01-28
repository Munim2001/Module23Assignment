import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController studentName = TextEditingController();
    TextEditingController rollNumber = TextEditingController();
    TextEditingController courseName = TextEditingController();

    void addStudentInfo(String name , int roll , String course) async {
      final studentData = {
        'name' : name,
        'rollNumber' : roll,
        'course' : course
      };

      await FirebaseFirestore.instance.collection('StudentInfo').add(studentData);
    }
    void showDialogFunction(BuildContext context) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Add Student Info'),
            actions: [
              TextField(
                controller: studentName,
                decoration: InputDecoration(
                  hintText: 'Enter Student Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
              SizedBox(height: 15),
              TextField(
                controller: rollNumber,
                decoration: InputDecoration(
                  hintText: 'Enter Student Roll Number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
              SizedBox(height: 15),
              TextField(
                controller: courseName,
                decoration: InputDecoration(
                  hintText: 'Enter Course Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  addStudentInfo(studentName.text, int.tryParse(rollNumber.text) ?? 0 , courseName.text);
                  print('${studentName.text} ${rollNumber.text} ${courseName.text}}');
                  // do something
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialogFunction(context);
        },
        child: Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('StudentInfo')
                .orderBy('rollNumber')
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No students found'));
          }
          final studentList = snapshot.data!.docs;
          return ListView.builder(
            itemCount: studentList.length,
            itemBuilder: (context, index) {
              final studentData = studentList[index];
              final data = studentData.data() as Map<String, dynamic>;

              return Padding(
                padding: const EdgeInsets.only(top: 15),
                child: ListTile(
                  title: Text(
                    data['name'].toString(),
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Course Name: ${data['course'].toString()}'),
                      Text('Roll Number: ${data['rollNumber'].toString()}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
