class TileModel {
  final String value;
  bool isRevealed;
  bool isMatched;

  TileModel({
    required this.value,
    this.isRevealed = false,
    this.isMatched = false,
  });
}
