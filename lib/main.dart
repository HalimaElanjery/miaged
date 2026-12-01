import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'pages/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyAuGeDRHj5FdU9BJrKsBALCpIMRACoNdS8",
      authDomain: "miaged-f2489.firebaseapp.com",
      projectId: "miaged-f2489",
      storageBucket: "miaged-f2489.firebasestorage.app",
      messagingSenderId: "170400013500",
      appId: "1:170400013500:web:1190313067ff4449c444b9",
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MIAGED',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}
// Fin du fichier main.dart
