// ignore_for_file: unused_import

import 'package:flutter/material.dart';

class Word {
  String english;
  String german;
  String article;
  String plural;
  String type;
  // Database id, null for words that were not loaded from Supabase.
  int? id;

  Word(this.english, this.german, this.article, this.plural, this.type,
      {this.id});
}
