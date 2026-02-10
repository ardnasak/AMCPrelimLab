import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../screens/login_screen.dart';
import '../screens/initial_preferences_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        print('🔄 AuthWrapper rebuilding - Connection: ${snapshot.connectionState}');

        // Show loading spinner while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          print('⏳ Waiting for auth state...');
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // If user is logged in, ALWAYS show Preferences screen
        if (snapshot.hasData) {
          print('✅ User logged in: ${snapshot.data?.email}');
          print('➡️ Showing Preferences Screen');
          return const InitialPreferencesScreen();
        }

        // If not logged in, show login screen
        print('🔓 No user - Showing Login Screen');
        return const LoginScreen();
      },
    );
  }
}