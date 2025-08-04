import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tile_model.dart';
import '../widgets/game_grid.dart';

class GameScreen extends StatefulWidget {
  final int level;
  const GameScreen({super.key, required this.level});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<TileModel> tiles = [];
  TileModel? firstSelected;
  TileModel? secondSelected;
  int moves = 0;
  int matches = 0;
  int timeLeft = 60;
  int initialTime = 60;
  Timer? timer;

  int? bestMoves;
  int? bestTime;

  late int gridX;
  late int gridY;

  final Map<int, Size> levelConfigs = {
    1: Size(2, 2),
    2: Size(3, 2),
    3: Size(4, 2),
    4: Size(4, 3),
    5: Size(5, 4),
    6: Size(6, 4),
    7: Size(6, 5),
    8: Size(7, 5),
    9: Size(8, 5),
    10: Size(8, 6),
  };

  final Map<int, int> timeLimits = {
    1: 30,
    2: 35,
    3: 40,
    4: 50,
    5: 60,
    6: 70,
    7: 75,
    8: 80,
    9: 90,
    10: 100,
  };

  @override
  void initState() {
    super.initState();
    _loadHighScore();
    _setupGame();
  }

  void _setupGame() {
    final size = levelConfigs[widget.level]!;
    gridX = size.width.toInt();
    gridY = size.height.toInt();

    int numPairs = (gridX * gridY) ~/ 2;
    List<String> values = List.generate(
      numPairs,
      (i) => String.fromCharCode(65 + i),
    );
    List<String> shuffled = [...values, ...values]..shuffle();

    tiles = shuffled.map((e) => TileModel(value: e)).toList();
    firstSelected = null;
    secondSelected = null;
    moves = 0;
    matches = 0;

    initialTime = timeLimits[widget.level]!;
    timeLeft = initialTime;

    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        timeLeft--;
        if (timeLeft <= 0) {
          t.cancel();
          _showEndDialog("⏱ Time's up!", "Try again.");
        }
      });
    });
  }

  void _onTap(int index) {
    if (tiles[index].isRevealed ||
        tiles[index].isMatched ||
        secondSelected != null) {
      return;
    }

    setState(() {
      tiles[index].isRevealed = true;

      if (firstSelected == null) {
        firstSelected = tiles[index];
      } else {
        secondSelected = tiles[index];
        moves++;

        if (firstSelected!.value == secondSelected!.value) {
          firstSelected!.isMatched = true;
          secondSelected!.isMatched = true;
          firstSelected = null;
          secondSelected = null;
          matches++;

          if (matches == tiles.length ~/ 2) {
            timer?.cancel();
            _saveHighScore();
            _showEndDialog(
              "🎉 Level Complete!",
              "Moves: $moves\nTime left: $timeLeft sec",
            );
          }
        } else {
          Future.delayed(const Duration(milliseconds: 800), () {
            setState(() {
              firstSelected!.isRevealed = false;
              secondSelected!.isRevealed = false;
              firstSelected = null;
              secondSelected = null;
            });
          });
        }
      }
    });
  }

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      bestMoves = prefs.getInt('level_${widget.level}_moves');
      bestTime = prefs.getInt('level_${widget.level}_time');
    });
  }

  Future<void> _saveHighScore() async {
    final prefs = await SharedPreferences.getInstance();

    int? savedMoves = prefs.getInt('level_${widget.level}_moves');
    int? savedTime = prefs.getInt('level_${widget.level}_time');

    bool isBetter = false;

    if (savedMoves == null ||
        moves < savedMoves ||
        (moves == savedMoves && timeLeft > (savedTime ?? 0))) {
      isBetter = true;
    }

    if (isBetter) {
      await prefs.setInt('level_${widget.level}_moves', moves);
      await prefs.setInt('level_${widget.level}_time', timeLeft);
      setState(() {
        bestMoves = moves;
        bestTime = timeLeft;
      });
    }
  }

  void _showEndDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("Back to Levels"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double tileSize = MediaQuery.of(context).size.width / gridX;

    return Scaffold(
      appBar: AppBar(
        title: Text("Level ${widget.level}"),
        actions: [
          Center(
            child: Text(
              "⏱ $timeLeft | 🔁 $moves   ",
              style: const TextStyle(fontSize: 16),
            ),
          ),
          IconButton(onPressed: _setupGame, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          if (bestMoves != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "🏆 Best: $bestMoves moves in $bestTime sec",
                style: const TextStyle(fontSize: 16),
              ),
            ),
          Expanded(
            child: GameGrid(
              tiles: tiles,
              gridX: gridX,
              tileSize: tileSize,
              onTap: _onTap,
            ),
          ),
        ],
      ),
    );
  }
}
