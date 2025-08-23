import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'symptoms_page.dart';
import 'news_page.dart';
import 'settings_page.dart';
import 'reminders_page.dart';
import 'mental_health_checkup_page.dart';
import 'social_feed_page.dart'; // Import the new page

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const SymptomsPage(),
    const NewsPage(),
    const PatientHomePage(),
    const MentalHealthCheckupPage(),
    const SettingsPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.08),
              blurRadius: 24,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white.withOpacity(0.95),
            selectedItemColor: Colors.teal[700],
            unselectedItemColor: Colors.blueGrey[300],
            showUnselectedLabels: false,
            elevation: 0,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 0.2,
            ),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite_rounded),
                label: 'Health',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.article_rounded),
                label: 'Articles',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.local_hospital_rounded),
                label: 'Doctors',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.volunteer_activism_rounded),
                label: 'Mental Health',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _signOut(BuildContext context) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }
}






// appBar: AppBar(
//   title: const Text(
//     "MEDBOT",
//     style: TextStyle(
//       fontWeight: FontWeight.bold,
//       fontSize: 24,
//       color: Colors.white
//     ),
//   ),
//   centerTitle: true,
//   backgroundColor: Colors.transparent, // Makes the AppBar transparent
//   elevation: 0, // Removes shadow for a flat look
//   flexibleSpace: Container(
//     decoration: BoxDecoration(
//       gradient: LinearGradient(
//         colors: [Colors.blue[800]!, Colors.blue[900]!], // Navy blue gradient
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//       ),
//     ),
//   ),
//   actions: [
//     IconButton(
//       icon: const Icon(Icons.logout, color: Colors.white), // Set icon color to white
//       onPressed: () => _signOut(context),
//       tooltip: 'Logout', // Optional tooltip
//     ),
//
//   ],
// ),

//
// Choose or Create Standardized Questionnaires
// For a credible foundation, use established mental health scales, such as:
// PHQ-9 for depression screening.
// GAD-7 for anxiety assessment.
// DASS-21 for depression, anxiety, and stress.
// Mood tracking with a simple rating (e.g., 1-10) or descriptive options like "Happy," "Stressed," "Calm," etc.
// You could also create custom questions if you have a specific angle, but validated scales are often better for reliability.