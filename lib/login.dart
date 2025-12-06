import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rbac_app/memberdash.dart';
import 'package:rbac_app/superdash.dart';
import 'package:rbac_app/teamlead.dart';
import 'options.dart';

class login extends StatefulWidget {
  const login({super.key});

  @override
  State<login> createState() => _loginState();
}

class _loginState extends State<login> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController pwController = TextEditingController();

  String selectedRole = "Member"; // default

  final List<String> roles = [
    "Super Admin",
    "Chapter Lead",
    "Team Lead",
    "Member",
  ];

  Future<void> loginUser() async {
    String email = emailController.text.trim();
    String password = pwController.text.trim();
    String role = selectedRole;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Please enter all fields",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
      );
      return;
    }

    try {
      // Query Firestore for users with matching email
      final query = await FirebaseFirestore.instance
          .collection("users")
          .where("email", isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "User not found!",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
        );
        return;
      }

      final userData = query.docs.first.data();

      // Check password under 'pw' field (not 'password')
      if (userData["pw"] != password) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Incorrect password!",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
        );
        return;
      }

      // Role check
      if (userData["role"] != role) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Role does not match! Select correct role.",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
        );
        return;
      }

      // LOGIN SUCCESS
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Login Successful ✅",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
      );


      if (role == "Super Admin"){
        Navigator.push(context, MaterialPageRoute(builder: (context)=>Dashboard()));
      }
      if(role=="Member"){
        Navigator.push(context, MaterialPageRoute(builder: (context)=>MemberDashboard()));
      }
      if(role=="Team Lead"){
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>TeamLeadDashboard()));
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Error: $e",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 130,
            backgroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(11.0),
              child: IconButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => options()),
                  );
                },
                icon: Icon(
                  Icons.arrow_back_ios,
                  size: 35,
                  color: Colors.pink,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 30)),
          SliverToBoxAdapter(
            child: Icon(
              Icons.login_rounded,
              color: Colors.pink,
              size: 140,
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 40)),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // EMAIL Field
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: TextField(
                    style: TextStyle(fontSize: 30),
                    controller: emailController,
                    decoration: InputDecoration(
                      suffixIcon: Icon(Icons.email, color: Colors.pink, size: 33),
                      hintText: 'Enter Email',
                      hintStyle: TextStyle(fontSize: 30, color: Colors.black),
                      fillColor: Colors.grey.shade300,
                      filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),

                // PASSWORD Field
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: TextField(
                    style: TextStyle(fontSize: 30),
                    controller: pwController,
                    decoration: InputDecoration(
                      suffixIcon: Icon(Icons.lock, color: Colors.pink, size: 33),
                      hintText: 'Enter Password',
                      hintStyle: TextStyle(fontSize: 30, color: Colors.black),
                      fillColor: Colors.grey.shade300,
                      filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
                    ),
                    keyboardType: TextInputType.text,
                    obscureText: true,
                  ),
                ),

                // ROLE DROPDOWN (UI SAME style)
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: Colors.black),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedRole,
                        icon: Icon(Icons.arrow_drop_down, color: Colors.pink, size: 40),
                        isExpanded: true,
                        style: TextStyle(fontSize: 28, color: Colors.black),
                        items: roles.map((role) {
                          return DropdownMenuItem(
                            value: role,
                            child: Text(role, style: TextStyle(fontSize: 30)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => selectedRole = value!);
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SliverToBoxAdapter(child: SizedBox(height: 20)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.pink),
                onPressed: loginUser,
                child: Text(
                  "Login",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
