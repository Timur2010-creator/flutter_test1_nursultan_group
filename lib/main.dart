import 'package:flutter/material.dart';
import 'game_board_screen.dart';

void main() {
  runApp(const FindPairApp());
}

class FindPairApp extends StatelessWidget {
  const FindPairApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Игра "Найти пару"',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const GameBoardScreen(),
    );
  }
}