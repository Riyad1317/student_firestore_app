import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// মেইন ফাংশন: অ্যাপ এখান থেকেই শুরু হয়
void main() async {
  // ১. ফ্লাটার বাইন্ডিং ইনিশিয়ালাইজ করা
  WidgetsFlutterBinding.ensureInitialized();

  // ২. ফায়ারবেস অ্যাপ ইনিশিয়ালাইজ করা
  await Firebase.initializeApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Data App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const StudentListScreen(),
    );
  }
}

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  // ফায়ারস্টোর কালেকশন রেফারেন্স (নাম 'students' হতে হবে যা ডেটাবেসে দিয়েছেন)
  final CollectionReference _studentsCollection =
  FirebaseFirestore.instance.collection('students');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student List"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      // StreamBuilder রিয়েল-টাইম ডেটা আপডেটের জন্য ব্যবহার করা হয়
      body: StreamBuilder(
        stream: _studentsCollection.snapshots(), // ডেটা ফ্লো এখান থেকে আসবে
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {

          // ১. যদি কোনো এরর থাকে
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          // ২. যদি ডেটা লোড হতে সময় নেয় (লোডিং ইনডিকেটর দেখাবে)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ৩. যদি ডেটাবেস খালি থাকে
          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No student data found!'));
          }

          // ৪. সফলভাবে ডেটা লোড হলে ListView দেখাবে
          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              // প্রতিটি ডকুমেন্টের ডেটা নেওয়া
              final DocumentSnapshot document = snapshot.data!.docs[index];
              final Map<String, dynamic> data =
              document.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    child: Text(
                      // rollNumber কে String এ কনভার্ট করা হচ্ছে
                      data['rollNumber'].toString(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(
                    data['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("Course: ${data['course']}"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}