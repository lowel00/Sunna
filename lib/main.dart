import 'package:flutter/material.dart';
import 'package:dini_uygulama/pages/main_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sunna',
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
      home: const MainPage(),
    );
  }
}
