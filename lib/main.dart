import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:medbot1/pages/homepage.dart';        // Your existing home page (we'll replace it)
import 'package:medbot1/pages/login_page.dart';
import 'package:medbot1/pages/splash_screen.dart';
import 'package:medbot1/pages/doctor_home_page.dart'; // Add your DoctorHomePage here
 // Add your PatientHomePage here

import 'package:medbot1/services/auth_service.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AuthService(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        home: const RoleBasedHome(),
      ),
    );
  }
}

// New widget for role-based redirection
class RoleBasedHome extends StatefulWidget {
  const RoleBasedHome({super.key});

  @override
  State<RoleBasedHome> createState() => _RoleBasedHomeState();
}

class _RoleBasedHomeState extends State<RoleBasedHome> {
  String? userRole;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        isLoading = false;
        userRole = null;
      });
      return;
    }

    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (doc.exists) {
      setState(() {
        userRole = doc['role'] ?? 'Patient'; // fallback role
        isLoading = false;
      });
    } else {
      setState(() {
        userRole = null;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    if (!authService.isAuthenticated) {
      return const SplashScreen();
    }

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (userRole == 'Doctor') {
      return const DoctorHomePage();
    } else if (userRole == 'Patient') {
      return const HomePage();
    } else {
      return const Scaffold(
        body: Center(child: Text('User role not recognized')),
      );
    }
  }
}
