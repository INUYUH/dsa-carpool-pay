import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'db.dart';
import 'firebase_options.dart';
import 'screens/driver_home.dart';
import 'screens/login_screen.dart';
import 'screens/passenger_home.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const CarpoolApp());
}

class CarpoolApp extends StatelessWidget {
  const CarpoolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DSA Carpool Pay',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: const AuthGate(),
    );
  }
}

/// Shows Login if nobody is logged in. After login, opens Passenger or Driver
/// home based on the role saved in users/{uid}.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnap) {
        final user = authSnap.data;
        if (user == null) return const LoginScreen();
        return StreamBuilder(
          stream: userRef(user.uid).onValue,
          builder: (context, snap) {
            final role = asMap(snap.data?.snapshot.value)['role'];
            if (role == null) {
              return const Scaffold(body: Center(child: CircularProgressIndicator(color: kBlue)));
            }
            return role == 'driver' ? const DriverHome() : const PassengerHome();
          },
        );
      },
    );
  }
}
