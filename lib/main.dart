import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:codesnip/controllers/snippet_controller.dart';

import 'package:codesnip/views/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SnippetController.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SnippetController(),
      child: MaterialApp(
        title: 'CodeSnip',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF111114),
          textTheme: GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme),
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: Color(0xFF23232E),
            contentTextStyle: TextStyle(color: Color(0xFFE8E8E8)),
          ),
        ),
        home: const HomePage(),
      ),
    );
  }
}
