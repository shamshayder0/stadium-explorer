import 'package:flutter/material.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(const StadiumExplorerApp());
}

class StadiumExplorerApp extends StatelessWidget {
  const StadiumExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFFF5F7F4);
    const green = Color(0xFF176B4D);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stadium Explorer',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          primary: green,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: Color(0xFF17251F),
          elevation: 0,
          centerTitle: false,
        ),
        fontFamily: 'Roboto',
      ),
      home: const MainScreen(),
    );
  }
}
