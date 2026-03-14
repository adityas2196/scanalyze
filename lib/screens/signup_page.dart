import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scanalyze/controllers/user_data_providers.dart';
import 'package:scanalyze/navscreen.dart';
import 'package:scanalyze/screens/home_page.dart';
import 'package:scanalyze/screens/login_page.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {

  UserDataProvider userDataProvider = UserDataProvider();

  @override
  void initState() {
    super.initState();

    userDataProvider = Provider.of<UserDataProvider>(context, listen: false);
  }


  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(), // listens for sign-in / sign-out
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = snapshot.data;
        if (user == null) {
          return LoginPage(); // your widget for sign-in / onboarding
        } else {
          return NavScreen(email: user.email); // your main app widget
        }
      },
    );
  }
}
