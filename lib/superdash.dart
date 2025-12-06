import 'package:flutter/material.dart';
import 'home.dart';  // Replace with your actual home screen import
import 'superadmin/manageteam.dart'; // Replace with actual file for Manage Team screen
import 'superadmin/viewall.dart'; // Replace with actual file for View All Members screen
import 'superadmin/viewadmin.dart'; // Replace with actual file for View All Admins screen
import 'package:rbac_app/superadmin/viewchaps.dart'; // Replace with actual file for View All Chapter Leads screen

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade100,
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        title: const Text(
          "Dashboard",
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
            child: SizedBox(
              height: 420,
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
                    physics:
                    const NeverScrollableScrollPhysics(), // no scrolling inside grid
                    children: [
                      buildGrid(
                        icon: Icons.group_add,
                        label: "Manage Team",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ManageTeamLeadsScreen(),
                            ),
                          );
                        },
                      ),
                      buildGrid(
                        icon: Icons.group,
                        label: "View All Members",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ViewAllMembersScreen(),
                            ),
                          );
                        },
                      ),
                      buildGrid(
                        icon: Icons.admin_panel_settings,
                        label: "View All Admins",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ViewAdminsScreen(),
                            ),
                          );
                        },
                      ),
                      buildGrid(
                        icon: Icons.account_tree,
                        label: "View All Chapter Leads",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ViewChaps(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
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