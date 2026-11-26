import 'package:vocabapp/model/worte.dart';
import 'package:flutter/material.dart';

class Lesson {
  // Database id, null for lessons that were not loaded from Supabase.
  int? id;
  String name;
  List<Word> words;
  Set<Word> wrongWords = {};
  Color lessonColor;

  Lesson({this.id, required this.name, required this.words, required this.lessonColor});
}
