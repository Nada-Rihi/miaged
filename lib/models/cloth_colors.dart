import 'package:flutter/material.dart';

const Map<String, Color> clothColors = {
  'Noir': Color(0xFF111111),
  'Marron': Color(0xFF6B4226),
  'Beige': Color(0xFFD9C3A0),
  'Blanc': Color(0xFFFFFFFF),
  'Gris': Color(0xFF8E8E8E),
  'Bleu': Color(0xFF1F3A93),
  'Rouge': Color(0xFFB3261E),
  'Vert': Color(0xFF2E6B3A),
};

Color colorFromName(String name) => clothColors[name] ?? Colors.grey;