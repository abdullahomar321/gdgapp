import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageTeamLeadsScreen extends StatefulWidget {
  const ManageTeamLeadsScreen({super.key});

  @override
  State<ManageTeamLeadsScreen> createState() => _ManageTeamLeadsScreenState();
}

class _ManageTeamLeadsScreenState extends State<ManageTeamLeadsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController nameController = TextEditingController();

  final TextEditingController deleteEmailController = TextEditingController();

  Future<void> addTeamLead() async {
    String email = emailController.text.trim();
    String name = nameController.text.trim();

    if (email.isEmpty || name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter name and email to add.")),
      );
      return;
    }

    try {
      // Check if email already exists
      var existing = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .get();
      if (existing.docs.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User with this email already exists.")),
        );
        return;
      }

      // Add new team lead
      await _firestore.collection('users').add({
        'email': email,
        'name': name,
        'role': 'teamlead',
        'password': 'default123', // Add default pw, or leave blank as you want
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Team Lead added successfully.")),
      );
      emailController.clear();
      nameController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error adding team lead: $e")),
      );
    }
  }

  Future<void> deleteUserByEmail(String email) async {
    try {
      var query = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.trim())
          .get();

      if (query.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No user found with this email.")),
        );
        return;
      }

      for (var doc in query.docs) {
        await _firestore.collection('users').doc(doc.id).delete();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User deleted successfully.")),
      );
      deleteEmailController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting user: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Team Leads"),
        backgroundColor: Colors.pinkAccent,
      ),
      backgroundColor: Colors.pink.shade100,
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Add Team Lead Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.pink.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text(
                    "Add Team Lead",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: "Name",
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: "Email",
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pinkAccent,
                    ),
                    onPressed: addTeamLead,
                    child: const Text("Add"),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Delete User Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.pink.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text(
                    "Delete User (any role)",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: deleteEmailController,
                          decoration: const InputDecoration(
                            hintText: "Enter email to delete",
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pinkAccent,
                        ),
                        onPressed: () {
                          final email = deleteEmailController.text.trim();
                          if (email.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Please enter email.")),
                            );
                            return;
                          }
                          deleteUserByEmail(email);
                        },
                        child: const Text("Delete"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
