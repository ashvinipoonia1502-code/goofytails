import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoofyTails',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primaryColor: const Color(0xFFFF6B00)),
      // StreamBuilder watches Firebase auth state live
      // If user is logged in → go to HomeScreen
      // If user is logged out → go directly to LoginScreen
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Still checking — show loading spinner
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Color(0xFFFF6B00),
              body: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            );
          }
          // User is logged in → go to home
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          // Nobody logged in → show login screen directly
          return const LoginScreen();
        },
      ),
    );
  }
}
