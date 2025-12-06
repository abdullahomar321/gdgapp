// verify.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rbac_app/home.dart';

class Verify extends StatefulWidget {
  final String uid;
  final String email;
  final String username;
  final String name;
  final String role;
  final String chapterId;
  final String teamId;

  const Verify({
    super.key,
    required this.uid,
    required this.email,
    required this.username,
    required this.name,
    required this.role,
    required this.chapterId,
    required this.teamId,
  });

  @override
  State<Verify> createState() => _VerifyState();
}

class _VerifyState extends State<Verify> {
  bool emailVerified = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;
    emailVerified = user?.emailVerified ?? false;

    // start periodic check for email verification
    timer = Timer.periodic(const Duration(seconds: 2), (_) => checkEmailVerified());
  }

  Future<void> checkEmailVerified() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      timer?.cancel();
      return;
    }

    await user.reload();
    final verified = user.emailVerified;

    if (verified) {
      timer?.cancel();

      // Save user data in Firestore only after verified
      await FirebaseFirestore.instance.collection('users').doc(widget.uid).set({
        "email": widget.email,
        "username": widget.username,
        "name": widget.name,
        "role": widget.role,
        "chapterID": widget.chapterId,
        "teamID": widget.teamId,
      });

      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>Home()));
      }
    }

    setState(() {
      emailVerified = verified;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Text(
          emailVerified
              ? "Verified! Redirecting..."
              : "Please verify your email:\n${widget.email}",
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}
