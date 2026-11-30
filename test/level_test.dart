import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocabapp/model/Test.dart';
import 'package:vocabapp/model/lesson.dart';
import 'package:vocabapp/model/level.dart';
import 'package:vocabapp/model/worte.dart';

void main() {
  test('Test keeps its name and words', () {
    final test = Test(
      name: 'A1 Test',
      words: [
        Word('Table', 'Tisch', 'der', 'Tische', 'Noun'),
        Word('go', 'gehen', '', '', 'Verb'),
      ],
    );
    expect(test.name, 'A1 Test');
    expect(test.words.length, 2);
    expect(test.words.first.german, 'Tisch');
  });

  test('Level groups its lessons', () {
    final level = Level(
      name: 'A1',
      lessons: [
        Lesson(
          name: 'Möbel',
          words: [Word('Table', 'Tisch', 'der', 'Tische', 'Noun')],
          lessonColor: Colors.orange,
        ),
        Lesson(
          name: 'Essen',
          words: [Word('Apple', 'Apfel', 'der', 'Äpfel', 'Noun')],
          lessonColor: Colors.green,
        ),
      ],
      color: Colors.blue,
    );
    expect(level.name, 'A1');
    expect(level.lessons.length, 2);
    expect(level.lessons.first.name, 'Möbel');
    expect(level.color, Colors.blue);
  });
}
