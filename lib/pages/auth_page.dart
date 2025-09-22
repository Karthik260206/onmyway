import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_page.dart';
import 'start_page.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  // Save user's email and displayName to Firestore if not already saved
  Future<void> _saveUserInfoIfNotExists(User user) async {
    final userDoc = FirebaseFirestore.instance.collection('users').doc(user.uid);

    final docSnapshot = await userDoc.get();

    // Only set user data if document does not already exist
    if (!docSnapshot.exists) {
      await userDoc.set({
        'email': user.email,
        'displayName': user.displayName ?? '',
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Show loading indicator while waiting for auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          final user = snapshot.data!;

          // Ensure user info is saved to Firestore after login
          _saveUserInfoIfNotExists(user);

          // Navigate to HomePage if user is logged in
          return const HomePage();
        } else {
          // Show StartPage if user is not logged in
          return const StartPage();
        }
      },
    );
  }
}
