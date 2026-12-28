import 'package:material_ui/material_ui.dart';
import 'kid_profile.dart';

class LessonLearnCard {
  final String emoji;
  final String title;
  final String detail;

  const LessonLearnCard({
    required this.emoji,
    required this.title,
    required this.detail,
  });

  factory LessonLearnCard.fromJson(Map<String, dynamic> json) {
    return LessonLearnCard(
      emoji: json['emoji'] as String? ?? '✨',
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
    );
  }
}

class EnglishLesson {
  final String id;
  final AgeBand ageBand;
  final int orderIndex;
  final String title;
  final String subtitle;
  final String emoji;
  final Color color;
  final List<LessonLearnCard> learnCards;
  final int questionCount;

  const EnglishLesson({
    required this.id,
    required this.ageBand,
    required this.orderIndex,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.learnCards,
    this.questionCount = 6,
  });

  static Color parseHexColor(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    final value = int.tryParse(
      cleaned.length == 6 ? 'FF$cleaned' : cleaned,
      radix: 16,
    );
    return value != null ? Color(value) : const Color(0xFF0EA5E9);
  }
}
