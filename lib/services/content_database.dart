import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../games/game_engine.dart';
import '../models/english_lesson.dart';
import '../models/kid_profile.dart';

class StoredChoiceRow {
  final String id;
  final String skill;
  final AgeBand ageBand;
  final String? lessonId;
  final ChoiceQuestion question;

  const StoredChoiceRow({
    required this.id,
    required this.skill,
    required this.ageBand,
    this.lessonId,
    required this.question,
  });
}

class StoredScrambleRow {
  final String id;
  final AgeBand ageBand;
  final String word;
  final String emoji;
  final String hint;

  const StoredScrambleRow({
    required this.id,
    required this.ageBand,
    required this.word,
    required this.emoji,
    required this.hint,
  });
}

/// SQLite-backed content store for MindSprint's English Lessons and
/// curated Word/Logic question banks, with per-kid anti-repeat tracking.
/// Falls back cleanly to in-memory JSON on Flutter Web.
class ContentDatabase {
  static const int _seedVersion = 2;
  static const String _dbName = 'mindsprint_content.db';

  final String? customDbPath;
  final bool useMemoryOnly;
  Database? _db;
  bool _initialized = false;

  // Web/in-memory fallback storage
  final List<EnglishLesson> _memLessons = [];
  final List<StoredChoiceRow> _memChoices = [];
  final List<StoredScrambleRow> _memScrambles = [];
  final Map<String, Set<String>> _memSeen = {};

  ContentDatabase({this.customDbPath, this.useMemoryOnly = false});

  bool get _isMemoryMode => kIsWeb || useMemoryOnly;
  bool get isReady => _initialized;

  Future<void> init() async {
    if (_initialized) return;

    final lessonsRaw =
        await rootBundle.loadString('assets/data/english_lessons.json');
    final bankRaw =
        await rootBundle.loadString('assets/data/question_bank.json');
    final lessonsJson = jsonDecode(lessonsRaw) as Map<String, dynamic>;
    final bankJson = jsonDecode(bankRaw) as Map<String, dynamic>;

    if (_isMemoryMode) {
      _loadIntoMemory(lessonsJson, bankJson);
      _initialized = true;
      return;
    }

    final dbPath = customDbPath ?? p.join(await getDatabasesPath(), _dbName);
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE metadata (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE english_lessons (
            id TEXT PRIMARY KEY,
            age_band TEXT NOT NULL,
            order_index INTEGER NOT NULL,
            title TEXT NOT NULL,
            subtitle TEXT NOT NULL,
            emoji TEXT NOT NULL,
            color_hex TEXT NOT NULL,
            learn_cards_json TEXT NOT NULL,
            question_count INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE choice_questions (
            id TEXT PRIMARY KEY,
            skill TEXT NOT NULL,
            age_band TEXT NOT NULL,
            lesson_id TEXT,
            badge TEXT NOT NULL,
            prompt TEXT NOT NULL,
            visual_header TEXT,
            options_json TEXT NOT NULL,
            explanation TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE word_scrambles (
            id TEXT PRIMARY KEY,
            age_band TEXT NOT NULL,
            word TEXT NOT NULL,
            emoji TEXT NOT NULL,
            hint TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE seen_questions (
            profile_id TEXT NOT NULL,
            question_id TEXT NOT NULL,
            seen_at INTEGER NOT NULL,
            PRIMARY KEY (profile_id, question_id)
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_choice_skill_band ON choice_questions(skill, age_band)',
        );
        await db.execute(
          'CREATE INDEX idx_choice_lesson ON choice_questions(lesson_id)',
        );
        await db.execute(
          'CREATE INDEX idx_scramble_band ON word_scrambles(age_band)',
        );
      },
    );

    final metaRows = await _db!.query(
      'metadata',
      where: 'key = ?',
      whereArgs: ['seed_version'],
    );
    final currentSeed = metaRows.isNotEmpty
        ? int.tryParse(metaRows.first['value'] as String? ?? '0') ?? 0
        : 0;

    if (currentSeed < _seedVersion) {
      await _seedSqlite(_db!, lessonsJson, bankJson);
    }

    _initialized = true;
  }

  Future<void> _seedSqlite(
    Database db,
    Map<String, dynamic> lessonsJson,
    Map<String, dynamic> bankJson,
  ) async {
    await db.transaction((txn) async {
      await txn.delete('english_lessons');
      await txn.delete('choice_questions');
      await txn.delete('word_scrambles');

      final batch = txn.batch();

      // 1. Seed English Lessons + their practice questions
      final lessons = (lessonsJson['lessons'] as List<dynamic>? ?? []);
      for (final rawLesson in lessons.whereType<Map<String, dynamic>>()) {
        final lessonId = rawLesson['id'] as String;
        final ageBand = rawLesson['ageBand'] as String;
        final questions =
            (rawLesson['questions'] as List<dynamic>? ?? []).whereType<Map<String, dynamic>>().toList();

        batch.insert('english_lessons', {
          'id': lessonId,
          'age_band': ageBand,
          'order_index': rawLesson['orderIndex'] as int? ?? 1,
          'title': rawLesson['title'] as String? ?? '',
          'subtitle': rawLesson['subtitle'] as String? ?? '',
          'emoji': rawLesson['emoji'] as String? ?? '📖',
          'color_hex': rawLesson['colorHex'] as String? ?? '#0EA5E9',
          'learn_cards_json': jsonEncode(rawLesson['learnCards'] ?? []),
          'question_count': questions.length,
        });

        for (final q in questions) {
          batch.insert('choice_questions', {
            'id': q['id'] as String,
            'skill': 'english_lesson',
            'age_band': ageBand,
            'lesson_id': lessonId,
            'badge': q['badge'] as String? ?? 'English',
            'prompt': q['prompt'] as String? ?? '',
            'visual_header': q['visualHeader'] as String?,
            'options_json': jsonEncode(q['options'] ?? []),
            'explanation': q['explanation'] as String? ?? '',
          });
        }
      }

      // 2. Seed Word Spark choice questions
      for (final q in (bankJson['wordChoices'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()) {
        batch.insert('choice_questions', {
          'id': q['id'] as String,
          'skill': 'reading',
          'age_band': q['ageBand'] as String,
          'lesson_id': null,
          'badge': q['badge'] as String? ?? 'Word Spark',
          'prompt': q['prompt'] as String? ?? '',
          'visual_header': q['visualHeader'] as String?,
          'options_json': jsonEncode(q['options'] ?? []),
          'explanation': q['explanation'] as String? ?? '',
        });
      }

      // 3. Seed Word Builder scrambles
      for (final s in (bankJson['wordScrambles'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()) {
        batch.insert('word_scrambles', {
          'id': s['id'] as String,
          'age_band': s['ageBand'] as String,
          'word': (s['word'] as String).toUpperCase(),
          'emoji': s['emoji'] as String? ?? '⭐',
          'hint': s['hint'] as String? ?? '',
        });
      }

      // 4. Seed Pattern Lab logic choices
      for (final q in (bankJson['logicChoices'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()) {
        batch.insert('choice_questions', {
          'id': q['id'] as String,
          'skill': 'logic',
          'age_band': q['ageBand'] as String,
          'lesson_id': null,
          'badge': q['badge'] as String? ?? 'Logic',
          'prompt': q['prompt'] as String? ?? '',
          'visual_header': q['visualHeader'] as String?,
          'options_json': jsonEncode(q['options'] ?? []),
          'explanation': q['explanation'] as String? ?? '',
        });
      }

      batch.insert(
        'metadata',
        {'key': 'seed_version', 'value': '$_seedVersion'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      await batch.commit(noResult: true);
    });
  }

  void _loadIntoMemory(
    Map<String, dynamic> lessonsJson,
    Map<String, dynamic> bankJson,
  ) {
    _memLessons.clear();
    _memChoices.clear();
    _memScrambles.clear();

    for (final rawLesson in (lessonsJson['lessons'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()) {
      final lessonId = rawLesson['id'] as String;
      final band = AgeBandMeta.fromName(rawLesson['ageBand'] as String);
      final cards = (rawLesson['learnCards'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(LessonLearnCard.fromJson)
          .toList();
      final questions = (rawLesson['questions'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList();

      _memLessons.add(
        EnglishLesson(
          id: lessonId,
          ageBand: band,
          orderIndex: rawLesson['orderIndex'] as int? ?? 1,
          title: rawLesson['title'] as String? ?? '',
          subtitle: rawLesson['subtitle'] as String? ?? '',
          emoji: rawLesson['emoji'] as String? ?? '📖',
          color: EnglishLesson.parseHexColor(
            rawLesson['colorHex'] as String? ?? '#0EA5E9',
          ),
          learnCards: cards,
          questionCount: questions.length,
        ),
      );

      for (final q in questions) {
        _memChoices.add(_choiceFromJson(q, 'english_lesson', band, lessonId));
      }
    }

    for (final q in (bankJson['wordChoices'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()) {
      final band = AgeBandMeta.fromName(q['ageBand'] as String);
      _memChoices.add(_choiceFromJson(q, 'reading', band, null));
    }

    for (final q in (bankJson['logicChoices'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()) {
      final band = AgeBandMeta.fromName(q['ageBand'] as String);
      _memChoices.add(_choiceFromJson(q, 'logic', band, null));
    }

    for (final s in (bankJson['wordScrambles'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()) {
      _memScrambles.add(
        StoredScrambleRow(
          id: s['id'] as String,
          ageBand: AgeBandMeta.fromName(s['ageBand'] as String),
          word: (s['word'] as String).toUpperCase(),
          emoji: s['emoji'] as String? ?? '⭐',
          hint: s['hint'] as String? ?? '',
        ),
      );
    }
  }

  StoredChoiceRow _choiceFromJson(
    Map<String, dynamic> q,
    String skill,
    AgeBand band,
    String? lessonId,
  ) {
    final options = (q['options'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    return StoredChoiceRow(
      id: q['id'] as String,
      skill: skill,
      ageBand: band,
      lessonId: lessonId,
      question: ChoiceQuestion(
        id: q['id'] as String,
        badge: q['badge'] as String? ?? 'Quiz',
        prompt: q['prompt'] as String? ?? '',
        visualHeader: q['visualHeader'] as String?,
        options: options,
        correctIndex: 0,
        explanation: q['explanation'] as String? ?? '',
      ),
    );
  }

  Future<List<EnglishLesson>> getEnglishLessons({AgeBand? ageBand}) async {
    if (!_initialized) await init();

    if (_isMemoryMode) {
      final filtered = ageBand == null
          ? List<EnglishLesson>.from(_memLessons)
          : _memLessons.where((l) => l.ageBand == ageBand).toList();
      filtered.sort((a, b) {
        final bandCmp = a.ageBand.index.compareTo(b.ageBand.index);
        return bandCmp != 0 ? bandCmp : a.orderIndex.compareTo(b.orderIndex);
      });
      return filtered;
    }

    final rows = await _db!.query(
      'english_lessons',
      where: ageBand != null ? 'age_band = ?' : null,
      whereArgs: ageBand != null ? [ageBand.name] : null,
      orderBy: 'order_index ASC',
    );

    final lessons = rows.map((row) {
      final cardsRaw = jsonDecode(row['learn_cards_json'] as String? ?? '[]');
      final cards = (cardsRaw is List ? cardsRaw : const [])
          .whereType<Map<String, dynamic>>()
          .map(LessonLearnCard.fromJson)
          .toList();
      return EnglishLesson(
        id: row['id'] as String,
        ageBand: AgeBandMeta.fromName(row['age_band'] as String),
        orderIndex: row['order_index'] as int? ?? 1,
        title: row['title'] as String? ?? '',
        subtitle: row['subtitle'] as String? ?? '',
        emoji: row['emoji'] as String? ?? '📖',
        color: EnglishLesson.parseHexColor(
          row['color_hex'] as String? ?? '#0EA5E9',
        ),
        learnCards: cards,
        questionCount: row['question_count'] as int? ?? 6,
      );
    }).toList();

    lessons.sort((a, b) {
      final bandCmp = a.ageBand.index.compareTo(b.ageBand.index);
      return bandCmp != 0 ? bandCmp : a.orderIndex.compareTo(b.orderIndex);
    });
    return lessons;
  }

  Future<List<ChoiceQuestion>> getLessonQuestions(
    String lessonId, {
    Random? random,
  }) async {
    if (!_initialized) await init();
    final rng = random ?? Random();

    List<ChoiceQuestion> rawQuestions;
    if (_isMemoryMode) {
      rawQuestions = _memChoices
          .where((c) => c.lessonId == lessonId)
          .map((c) => c.question)
          .toList();
    } else {
      final rows = await _db!.query(
        'choice_questions',
        where: 'lesson_id = ?',
        whereArgs: [lessonId],
      );
      rawQuestions = rows.map(_rowToChoiceQuestion).toList();
    }

    rawQuestions.shuffle(rng);
    return rawQuestions.map((q) => _shuffleChoiceOptions(q, rng)).toList();
  }

  /// Fetches choice questions prioritizing ones the kid has NOT seen yet!
  Future<List<ChoiceQuestion>> getAdaptiveChoiceQuestions({
    required String skill,
    required AgeBand ageBand,
    required String profileId,
    required int limit,
    Random? random,
  }) async {
    if (!_initialized) await init();
    final rng = random ?? Random();

    List<ChoiceQuestion> picked;
    if (_isMemoryMode) {
      final seen = _memSeen[profileId] ?? const <String>{};
      final matching = _memChoices
          .where((c) => c.skill == skill && c.ageBand == ageBand)
          .toList();
      final unseen = matching.where((c) => !seen.contains(c.id)).toList()
        ..shuffle(rng);
      final alreadySeen = matching.where((c) => seen.contains(c.id)).toList()
        ..shuffle(rng);
      picked = [...unseen, ...alreadySeen]
          .take(limit)
          .map((c) => c.question)
          .toList();
    } else {
      // Unseen questions (seen_at IS NULL) always sort before previously seen ones.
      final rows = await _db!.rawQuery(
        '''
        SELECT q.*
        FROM choice_questions q
        LEFT JOIN seen_questions s
          ON s.question_id = q.id AND s.profile_id = ?
        WHERE q.skill = ? AND q.age_band = ?
        ORDER BY (s.seen_at IS NOT NULL) ASC, s.seen_at ASC, RANDOM()
        LIMIT ?
        ''',
        [profileId, skill, ageBand.name, limit],
      );
      picked = rows.map(_rowToChoiceQuestion).toList();
    }

    return picked.map((q) => _shuffleChoiceOptions(q, rng)).toList();
  }

  /// Fetches Word Builder scrambles prioritizing unseen ones for this kid!
  Future<List<ScrambleQuestion>> getAdaptiveScrambles({
    required AgeBand ageBand,
    required String profileId,
    required int limit,
    Random? random,
  }) async {
    if (!_initialized) await init();
    final rng = random ?? Random();

    List<StoredScrambleRow> rows;
    if (_isMemoryMode) {
      final seen = _memSeen[profileId] ?? const <String>{};
      final matching =
          _memScrambles.where((s) => s.ageBand == ageBand).toList();
      final unseen = matching.where((s) => !seen.contains(s.id)).toList()
        ..shuffle(rng);
      final alreadySeen = matching.where((s) => seen.contains(s.id)).toList()
        ..shuffle(rng);
      rows = [...unseen, ...alreadySeen].take(limit).toList();
    } else {
      final raw = await _db!.rawQuery(
        '''
        SELECT w.*
        FROM word_scrambles w
        LEFT JOIN seen_questions s
          ON s.question_id = w.id AND s.profile_id = ?
        WHERE w.age_band = ?
        ORDER BY (s.seen_at IS NOT NULL) ASC, s.seen_at ASC, RANDOM()
        LIMIT ?
        ''',
        [profileId, ageBand.name, limit],
      );
      rows = raw
          .map(
            (r) => StoredScrambleRow(
              id: r['id'] as String,
              ageBand: AgeBandMeta.fromName(r['age_band'] as String),
              word: r['word'] as String,
              emoji: r['emoji'] as String? ?? '⭐',
              hint: r['hint'] as String? ?? '',
            ),
          )
          .toList();
    }

    return rows.map((row) {
      final letters = row.word.toUpperCase().split('');
      final scrambled = List<String>.from(letters);
      var attempts = 0;
      while (scrambled.join() == row.word.toUpperCase() && attempts < 10) {
        scrambled.shuffle(rng);
        attempts++;
      }
      return ScrambleQuestion(
        id: row.id,
        badge: 'Word Builder',
        emoji: row.emoji,
        hint: row.hint,
        answer: row.word.toUpperCase(),
        scrambledLetters: scrambled,
      );
    }).toList();
  }

  Future<void> markQuestionsSeen({
    required String profileId,
    required Iterable<String> questionIds,
  }) async {
    final ids = questionIds.where((id) => id.isNotEmpty).toList();
    if (ids.isEmpty) return;
    if (!_initialized) await init();

    if (_isMemoryMode) {
      final set = _memSeen.putIfAbsent(profileId, () => <String>{});
      set.addAll(ids);
      return;
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final batch = _db!.batch();
    for (final qid in ids) {
      batch.insert(
        'seen_questions',
        {
          'profile_id': profileId,
          'question_id': qid,
          'seen_at': nowMs,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<int> totalQuestionCount() async {
    if (!_initialized) await init();
    if (_isMemoryMode) {
      return _memChoices.length + _memScrambles.length;
    }
    final c1 = Sqflite.firstIntValue(
          await _db!.rawQuery('SELECT COUNT(*) FROM choice_questions'),
        ) ??
        0;
    final c2 = Sqflite.firstIntValue(
          await _db!.rawQuery('SELECT COUNT(*) FROM word_scrambles'),
        ) ??
        0;
    return c1 + c2;
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
    _initialized = false;
  }

  ChoiceQuestion _rowToChoiceQuestion(Map<String, Object?> row) {
    final rawOpts = jsonDecode(row['options_json'] as String? ?? '[]');
    final options =
        (rawOpts is List ? rawOpts : const []).map((e) => e.toString()).toList();
    return ChoiceQuestion(
      id: row['id'] as String?,
      badge: row['badge'] as String? ?? 'Quiz',
      prompt: row['prompt'] as String? ?? '',
      visualHeader: row['visual_header'] as String?,
      options: options,
      correctIndex: 0,
      explanation: row['explanation'] as String? ?? '',
    );
  }

  ChoiceQuestion _shuffleChoiceOptions(ChoiceQuestion q, Random rng) {
    if (q.options.isEmpty) return q;
    final correctText = q.options[q.correctIndex];
    final shuffled = List<String>.from(q.options)..shuffle(rng);
    return ChoiceQuestion(
      id: q.id,
      badge: q.badge,
      prompt: q.prompt,
      visualHeader: q.visualHeader,
      options: shuffled,
      correctIndex: shuffled.indexOf(correctText),
      explanation: q.explanation,
    );
  }
}
