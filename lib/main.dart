
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scanalyze/controllers/receipt_provider.dart';
import 'package:scanalyze/controllers/user_data_providers.dart';
import 'package:scanalyze/navscreen.dart';
import 'package:scanalyze/screens/login_page.dart';
import 'package:scanalyze/screens/signup_page.dart';
import 'controllers/custom_auth_provider.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  await FirebaseAppCheck.instance.activate(
    // androidProvider: AndroidProvider.playIntegrity, // or AndroidProvider.debug for testing
    androidProvider: AndroidProvider.debug, // or AndroidProvider.debug for testing
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserDataProvider()),
        ChangeNotifierProvider(create: (_) => CustomAuthProvider()),
        ChangeNotifierProvider(create: (_) => ReceiptProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: SignupPage(),
      // home: IndividualEventsPage(event: {}),
    );
  }
}

