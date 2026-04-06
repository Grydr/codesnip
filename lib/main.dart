import 'package:flutter/material.dart';

import 'pages/home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "CodeSnip",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0x0001B20A)
          
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}