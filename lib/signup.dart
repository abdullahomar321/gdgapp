import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'options.dart';

class signup extends StatefulWidget {
  const signup({super.key});

  @override
  State<signup> createState() => _signupState();
}

class _signupState extends State<signup> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController pwController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController chapterIdController = TextEditingController();
  final TextEditingController teamIdController = TextEditingController();

  String? selectedRole;

  final List<String> roles = [
    "Super Admin",
    "Admin",
    "Chapter Lead",
    "Team Lead",
    "Member",
  ];

  bool loading = false;

  void showSnackBar(String message, [Color color = Colors.red]) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  Future<void> signUpAndStore() async {
    final username = usernameController.text.trim();
    final password = pwController.text.trim();
    final email = emailController.text.trim();
    final name = nameController.text.trim();
    final chapterId = chapterIdController.text.trim();
    final teamId = teamIdController.text.trim();
    final role = selectedRole;

    if (username.isEmpty ||
        password.isEmpty ||
        email.isEmpty ||
        name.isEmpty ||
        role == null ||
        chapterId.isEmpty ||
        teamId.isEmpty) {
      showSnackBar("Please fill all fields");
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final userDoc = FirebaseFirestore.instance.collection('users').doc(email);

      // Check if user exists
      final docSnapshot = await userDoc.get();
      if (docSnapshot.exists) {
        showSnackBar("Email already registered");
        setState(() => loading = false);
        return;
      }

      // Save user data including password under "pw" in Firestore
      await userDoc.set({
        "username": username,
        "pw": password,
        "email": email,
        "name": name,
        "role": role,
        "chapterId": chapterId,
        "teamId": teamId,
      });

      showSnackBar("Signup successful", Colors.green);

      // Navigate back or to some other screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => options()),
      );
    } catch (e) {
      showSnackBar("Error: $e");
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 110,
            backgroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(11.0),
              child: IconButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => options()),
                  );
                },
                icon: const Icon(
                  Icons.arrow_back_ios,
                  size: 35,
                  color: Colors.pink,
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 5)),
          const SliverToBoxAdapter(
            child: Icon(
              Icons.app_registration_rounded,
              color: Colors.pink,
              size: 140,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Username
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: TextField(
                    controller: usernameController,
                    decoration: InputDecoration(
                      suffixIcon: const Icon(
                        Icons.person,
                        color: Colors.pinkAccent,
                        size: 33,
                      ),
                      hintText: 'Enter Username',
                      fillColor: Colors.grey,
                      filled: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13)),
                    ),
                    style: TextStyle(fontSize: 30),
                  ),
                ),

                // Password
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: TextField(
                    controller: pwController,
                    decoration: InputDecoration(
                      suffixIcon: const Icon(
                        Icons.lock,
                        color: Colors.pink,
                        size: 33,
                      ),
                      hintText: 'Enter Password',
                      fillColor: Colors.grey,
                      filled: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13)),
                    ),
                    obscureText: true,
                    style: TextStyle(fontSize: 30),
                  ),
                ),

                // Email
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      suffixIcon: const Icon(
                        Icons.email,
                        color: Colors.pink,
                        size: 33,
                      ),
                      hintText: 'Enter Email',
                      fillColor: Colors.grey,
                      filled: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13)),
                    ),
                    style: TextStyle(fontSize: 30),
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),

                // Name
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      suffixIcon: const Icon(
                        Icons.badge,
                        color: Colors.pink,
                        size: 33,
                      ),
                      hintText: 'Enter Name',
                      fillColor: Colors.grey,
                      filled: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13)),
                    ),
                    style: TextStyle(fontSize: 30),
                  ),
                ),

                // Role Dropdown
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: selectedRole,
                      decoration: const InputDecoration(border: InputBorder.none),
                      hint: const Text(
                        "Select Role",
                        style: TextStyle(fontSize: 16),
                      ),
                      icon: const Icon(Icons.work, color: Colors.pink, size: 33),
                      items: roles.map((role) {
                        return DropdownMenuItem(
                          value: role,
                          child: Text(role, style: TextStyle(fontSize: 30)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedRole = value;
                        });
                      },
                    ),
                  ),
                ),

                // Chapter ID
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: TextField(
                    controller: chapterIdController,
                    decoration: InputDecoration(
                      suffixIcon: const Icon(
                        Icons.account_tree,
                        color: Colors.pink,
                        size: 33,
                      ),
                      hintText: 'Enter Chapter ID',
                      fillColor: Colors.grey,
                      filled: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13)),
                    ),
                    style: TextStyle(fontSize: 30),
                  ),
                ),

                // Team ID
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: TextField(
                    controller: teamIdController,
                    decoration: InputDecoration(
                      suffixIcon: const Icon(
                        Icons.group,
                        color: Colors.pink,
                        size: 33,
                      ),
                      hintText: 'Enter Team ID',
                      fillColor: Colors.grey,
                      filled: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13)),
                    ),
                    style: TextStyle(fontSize: 30),
                  ),
                ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  padding: EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: loading ? null : signUpAndStore,
                child: loading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text(
                  "Sign Up",
                  style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
