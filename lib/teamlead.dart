import 'package:flutter/material.dart';
import 'package:rbac_app/teams/makechapter.dart';
import 'package:rbac_app/teams/makemeetings.dart';
import 'package:rbac_app/teams/manageteams.dart';
import 'home.dart';

class TeamLeadDashboard extends StatelessWidget {
  const TeamLeadDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade100,
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        title: const Text(
          "Team Lead Dashboard",
          style: TextStyle(
            fontSize: 34,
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
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,  // <-- important to allow GridView to size itself
                  children: [
                    buildGrid(
                      icon: Icons.group,
                      label: "Manage Teams",
                      onTap: () {
                        Navigator.pushReplacement(context, 
                            MaterialPageRoute(builder: (context)=>ManageTeamsScreen()));
                      },
                    ),
                    buildGrid(
                      icon: Icons.account_tree,
                      label: "Make Chapters",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MakeChapterScreen(teamLeadEmail: 'teamlead@example.com'),
                          ),
                        );
                      },
                    ),
                    buildGrid(
                      icon: Icons.meeting_room,
                      label: "Book Meetings",
                      onTap: () {
                        Navigator.pushReplacement(context, 
                            MaterialPageRoute(builder: (context)=>MakeMeetingsScreen()));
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
