import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'chat_page.dart';

class PatientHomePage extends StatefulWidget {
  const PatientHomePage({super.key});

  @override
  _PatientHomePageState createState() => _PatientHomePageState();
}

class _PatientHomePageState extends State<PatientHomePage> {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  late String _patientId;
  List<Map<String, dynamic>> _doctors = [];
  bool _isLoading = true;

  final LinearGradient darkBlueGradient = const LinearGradient(
    colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  void initState() {
    super.initState();
    _patientId = _auth.currentUser!.uid;
    _fetchDoctors();
  }

  Future<void> _fetchDoctors() async {
    final querySnapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'Doctor')
        .get();

    setState(() {
      _doctors = querySnapshot.docs.map((doc) {
        final data = doc.data();
        final email = data['email'] ?? '';
        final displayName = data['displayName'] ?? '';
        return {
          'uid': doc.id,
          'email': email,
          'displayName': displayName,
          'initials': _extractInitials(displayName.isNotEmpty ? displayName : email),
          'photoUrl': data['photoUrl'] ?? null,
          'specialty': data['specialty'] ?? 'General',
        };
      }).toList();
      _isLoading = false;
    });
  }

  String _extractInitials(String value) {
    if (value.isEmpty) return 'DR';
    final parts = value.split(' ');
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    } else if (value.length >= 2) {
      return value.substring(0, 2).toUpperCase();
    } else {
      return value[0].toUpperCase();
    }
  }

  void _openChat(String doctorId, String doctorLabel) {
    final chatId = [doctorId, _patientId]..sort();
    final chatDocId = chatId.join('_');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatPage(
          chatId: chatDocId,
          peerName: doctorLabel,
        ),
      ),
    );
  }

  Widget _buildDoctorCard(Map<String, dynamic> doctor) {
    final doctorLabel = doctor['displayName'].isNotEmpty
        ? 'Dr. ${doctor['displayName']}'
        : 'Dr. ${doctor['initials']}';
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      elevation: 6,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openChat(doctor['uid'], doctorLabel),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          child: Row(
            children: [
              doctor['photoUrl'] != null
                  ? CircleAvatar(
                radius: 28,
                backgroundImage: NetworkImage(doctor['photoUrl']),
              )
                  : CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFF1976D2),
                child: Text(
                  doctor['initials'],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctorLabel,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0D47A1),
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doctor['specialty'],
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.blueGrey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      doctor['email'],
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blueGrey.shade700,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () => _openChat(doctor['uid'], doctorLabel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                  shadowColor: Colors.black54,
                  padding: const EdgeInsets.symmetric(
                      vertical: 10, horizontal: 14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 20),
                    SizedBox(width: 6),
                    Text('Chat', style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 10),
        child: Container(
          decoration: BoxDecoration(
            gradient: darkBlueGradient,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                offset: const Offset(0, 3),
                blurRadius: 10,
              )
            ],
          ),
          child: SafeArea(
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: const Text(
                'Find Your Doctor',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                  letterSpacing: 0.3,
                ),
              ),
              centerTitle: true,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: kToolbarHeight + 50), // Increased space below appbar
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _doctors.isEmpty
                  ? const Center(
                child: Text(
                  'No doctors found.',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(
                    vertical: 8, horizontal: 12),
                itemCount: _doctors.length,
                itemBuilder: (context, index) =>
                    _buildDoctorCard(_doctors[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
