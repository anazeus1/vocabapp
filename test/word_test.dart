import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocabapp/model/lesson.dart';
import 'package:vocabapp/model/worte.dart';

void main() {
  test('Word keeps its fields', () {
    final word = Word('Table', 'Tisch', 'der', 'Tische', 'Noun');
    expect(word.english, 'Table');
    expect(word.german, 'Tisch');
    expect(word.article, 'der');
    expect(word.plural, 'Tische');
    expect(word.type, 'Noun');
  });

  test('Lesson starts without wrong words', () {
    final lesson = Lesson(
      name: 'Möbel',
      words: [Word('Table', 'Tisch', 'der', 'Tische', 'Noun')],
      lessonColor: Colors.orange,
    );
    expect(lesson.wrongWords, isEmpty);
    expect(lesson.words.length, 1);
  });
}
