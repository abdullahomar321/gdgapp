import 'package:flutter/material.dart';
import 'package:rbac_app/memberpackage/markattendance.dart';
import 'package:rbac_app/memberpackage/resign.dart';
import 'package:rbac_app/memberpackage/viewmeetings.dart';
import 'home.dart';

class MemberDashboard extends StatelessWidget {
  const MemberDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade100,
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        title: const Text(
          "Member Dashboard",
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            fontFamily: 'Jost',
            fontStyle: FontStyle.italic,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.home),
          tooltip: 'Home',
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const Home()),
            );
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Card(
              color: Colors.pink.shade300,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              elevation: 8,
              shadowColor: Colors.pink.shade700.withOpacity(0.6),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 24,
                  mainAxisSpacing: 24,
                  childAspectRatio: 1,
                  shrinkWrap: true,                // Add this
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    buildGrid(
                      icon: Icons.exit_to_app,
                      label: "Resign",
                      onTap: () {
                        Navigator.pushReplacement(context, 
                        MaterialPageRoute(builder: (context)=>ResignScreen()));
                      },
                    ),
                    buildGrid(
                      icon: Icons.check_circle_outline,
                      label: "Mark Attendance",
                      onTap: () {
                        Navigator.pushReplacement(context, 
                            MaterialPageRoute(builder: (context)=>MarkAttendance()));
                      },
                    ),
                    buildGrid(
                      icon: Icons.meeting_room,
                      label: "View Meeting",
                      onTap: () {
                        Navigator.pushReplacement(context, 
                            MaterialPageRoute(builder: (context)=>ViewMeetings()));
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildGrid({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.pink.shade500,
      borderRadius: BorderRadius.circular(20),
      elevation: 4,
      shadowColor: Colors.pink.shade700.withOpacity(0.5),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        splashColor: Colors.white24,
        highlightColor: Colors.white10,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white,
                child: Icon(
                  icon,
                  size: 45,
                  color: Colors.pink.shade700,
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontFamily: 'Jost',
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 3,
                        color: Colors.black26,
                        offset: Offset(1, 1),
                      )
                    ],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
