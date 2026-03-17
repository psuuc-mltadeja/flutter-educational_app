import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:tadeja_assignment7/firebase_options.dart';
import 'package:tadeja_assignment7/screens/landingScreen.dart';
import 'package:tadeja_assignment7/screens/loadingscreen.dart';
import 'package:tadeja_assignment7/screens/login.dart';
import 'package:tadeja_assignment7/screens/register.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
      builder: EasyLoading.init(),
    );
  }
}