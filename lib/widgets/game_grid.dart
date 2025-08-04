import 'package:flutter/material.dart';
import '../models/tile_model.dart';
import 'tile_widget.dart';

class GameGrid extends StatelessWidget {
  final List<TileModel> tiles;
  final int gridX;
  final double tileSize;
  final void Function(int) onTap;

  const GameGrid({
    super.key,
    required this.tiles,
    required this.gridX,
    required this.tileSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: tiles.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: gridX,
      ),
      itemBuilder: (context, index) {
        return TileWidget(
          model: tiles[index],
          size: tileSize,
          onTap: () => onTap(index),
        );
      },
    );
  }
}
