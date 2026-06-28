import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  // --- DELETE CONFIRMATION DIALOG ---
  void _confirmDelete(BuildContext context, DocumentReference taskRef) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete Task", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("This action cannot be undone. Are you sure?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCEL", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              taskRef.delete(); // Deletes the task from Firestore
              Navigator.pop(context);
            },
            child: const Text("DELETE", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    // Formatting date to match: SATURDAY, 27/6/2026
    String today = DateFormat('EEEE, d/M/y').format(DateTime.now()).toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFF2D5A27), // Deep Forest Green
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER SECTION ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(today, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13, letterSpacing: 1.1)),
                      const Text("My Task", style: TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.bold)),
                      const Text("organize, plan, manage, and track tasks", style: TextStyle(color: Colors.white70, fontSize: 14)),
                    ],
                  ),
                  // Themed Logout Button
                  GestureDetector(
                    onTap: () => FirebaseAuth.instance.signOut(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.logout, color: Color(0xFF2D5A27), size: 24),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // --- DYNAMIC TASK LIST ---
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(uid)
                      .collection('tasks')
                      .orderBy('createdAt', descending: false)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text("Your task list is empty.", style: TextStyle(color: Colors.white60)));
                    }

                    return ListView.builder(
                      itemCount: snapshot.data!.docs.length,
                      itemBuilder: (context, i) {
                        var taskDoc = snapshot.data!.docs[i];
                        var task = taskDoc.data() as Map<String, dynamic>;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 5))],
                          ),
                          child: Row(
                            children: [
                              // Circular Index
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: const Color(0xFF2D5A27),
                                child: Text("${i + 1}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 15),
                              // Task Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(task['title'] ?? "No Title", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
                                    const SizedBox(height: 4),
                                    Text(task['description'] ?? "", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                  ],
                                ),
                              ),
                              // Action Stack (Edit & Delete)
                              Column(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_note, color: Colors.black87, size: 26),
                                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditTaskScreen(
                                      taskId: taskDoc.id,
                                      initialTitle: task['title'],
                                      initialDesc: task['description'],
                                    ))),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.black87, size: 26),
                                    onPressed: () => _confirmDelete(context, taskDoc.reference),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      // --- CUSTOM SQUARE FLOATING ACTION BUTTON ---
      floatingActionButton: SizedBox(
        width: 75,
        height: 75,
        child: FloatingActionButton(
          elevation: 8,
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTaskScreen())),
          child: const Icon(Icons.add, color: Colors.black, size: 40),
        ),
      ),
    );
  }
}