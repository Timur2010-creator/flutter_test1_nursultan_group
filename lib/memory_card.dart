import 'package:flutter/material.dart';

class MemoryCard {
  final Color color;
  bool isFaceUp;
  bool isMatched;

  MemoryCard({
    required this.color,
    this.isFaceUp = false,
    this.isMatched = false,
  });
}