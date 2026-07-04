import 'package:flutter/material.dart';
import 'ticket_homepage.dart';
import 'app_colors.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Tiket Acara Kampus",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: AppColors.purple,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.purple,
          foregroundColor: Colors.white,
        ), // AppBarTheme
        useMaterial3: true,
      ), // ThemeData
      home: const TicketHomePage(),
    ); // MaterialApp
  }
}