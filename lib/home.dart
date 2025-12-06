import 'package:flutter/material.dart';
import 'package:rbac_app/options.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _homeState();
}

class _homeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            automaticallyImplyLeading: false,
            expandedHeight: 120,
            backgroundColor: Colors.white,
          ),
          SliverToBoxAdapter(
            child: Container(
              height: 200, // Fixed height instead of double.infinity
              width: double.infinity,
              color: Colors.white,
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: InkWell(
                onTap: () {
                  Navigator.pushReplacement(context, 
                  MaterialPageRoute(builder: (context)=>options()));
                },
                child: Stack(
                  children: [
                    // Outline text
                    Text(
                      'GDG Developers',
                      style: TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 4
                          ..color = Colors.black,
                      ),
                    ),
                    // Filled text on top
                    const Text(
                      'GDG Developers',
                      style: TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                        color: Colors.pinkAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
