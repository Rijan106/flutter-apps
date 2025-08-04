import 'package:flutter/material.dart';
import '../models/tile_model.dart';

class TileWidget extends StatelessWidget {
  final TileModel model;
  final double size;
  final VoidCallback onTap;

  const TileWidget({
    super.key,
    required this.model,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: model.isMatched
              ? Colors.green
              : model.isRevealed
              ? Colors.white
              : Colors.blue,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            model.isRevealed || model.isMatched ? model.value : '',
            style: TextStyle(
              fontSize: size * 0.4,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}
