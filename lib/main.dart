import 'package:flutter/material.dart';
import 'screens/level_selector_screen.dart';

void main() {
  runApp(const GameApp());
}

class GameApp extends StatelessWidget {
  const GameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memory Game',
      theme: ThemeData.dark(),
      debugShowCheckedModeBanner: false,
      home: const LevelSelectorScreen(),
    );
  }
}
