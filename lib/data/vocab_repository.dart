import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vocabapp/model/lesson.dart';
import 'package:vocabapp/model/level.dart';
import 'package:vocabapp/model/worte.dart';

/// Loads the vocabulary and the signed-in user's learning data from Supabase.
class VocabRepository {
  VocabRepository(this._client);

  final SupabaseClient _client;

  static const Map<String, MaterialColor> _materialColors = {
    'red': Colors.red,
    'pink': Colors.pink,
    'purple': Colors.purple,
    'blue': Colors.blue,
    'cyan': Colors.cyan,
    'green': Colors.green,
    'lightGreen': Colors.lightGreen,
    'lime': Colors.lime,
    'amber': Colors.amber,
    'orange': Colors.orange,
    'grey': Colors.grey,
  };

  static Color _color(String? name, int? shade) {
    if (name == 'deepOrangeAccent') {
      return Colors.deepOrangeAccent[shade ?? 400] ?? Colors.deepOrangeAccent;
    }
    final base = _materialColors[name] ?? Colors.grey;
    return (shade == null ? base : base[shade]) ?? base;
  }

  static String _type(String dbType) {
    switch (dbType) {
      case 'noun':
        return 'Noun';
      case 'verb':
        return 'Verb';
      default:
        return 'Other';
    }
  }

  /// All levels with their lessons and words, plus the user's saved wrong words.
  Future<List<Level>> getLevels() async {
    final rows = await _client
        .from('levels')
        .select('id, name, color_name, color_shade, position, '
            'lessons(id, name, color_name, color_shade, position, '
            'words(id, english, german, article, plural, word_type, position))')
        .order('position');

    final wrongIds = await getWrongWordIds();

    return (rows as List).map<Level>((l) {
      final lessonRows = List<Map<String, dynamic>>.from(l['lessons'] as List)
        ..sort((a, b) => (a['position'] as int).compareTo(b['position'] as int));
      final lessons = lessonRows.map<Lesson>((ls) {
        final wordRows = List<Map<String, dynamic>>.from(ls['words'] as List)
          ..sort(
              (a, b) => (a['position'] as int).compareTo(b['position'] as int));
        final words = wordRows
            .map<Word>((w) => Word(
                  w['english'] as String,
                  w['german'] as String,
                  w['article'] as String,
                  w['plural'] as String,
                  _type(w['word_type'] as String),
                  id: w['id'] as int,
                ))
            .toList();
        final lesson = Lesson(
          id: ls['id'] as int,
          name: ls['name'] as String,
          words: words,
          lessonColor:
              _color(ls['color_name'] as String?, ls['color_shade'] as int?),
        );
        lesson.wrongWords.addAll(words.where((w) => wrongIds.contains(w.id)));
        return lesson;
      }).toList();
      return Level(
        name: l['name'] as String,
        lessons: lessons,
        color: _color(l['color_name'] as String?, l['color_shade'] as int?),
      );
    }).toList();
  }

  Future<Set<int>> getWrongWordIds() async {
    final rows = await _client.from('user_wrong_words').select('word_id');
    return (rows as List).map<int>((r) => r['word_id'] as int).toSet();
  }

  Future<void> addWrongWord(int wordId) async {
    await _client
        .from('user_wrong_words')
        .upsert({'word_id': wordId}, onConflict: 'user_id,word_id');
  }

  Future<void> removeWrongWord(int wordId) async {
    await _client.from('user_wrong_words').delete().eq('word_id', wordId);
  }

  Future<void> saveTestResult(
      {required int lessonId, required int correct, required int total}) async {
    await _client.from('test_results').insert({
      'lesson_id': lessonId,
      'correct': correct,
      'total': total,
    });
  }
}
