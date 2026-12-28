import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

enum SkillType {
  math,
  reading,
  memory,
  logic,
}

extension SkillTypeMeta on SkillType {
  String get id => name;

  String get label => switch (this) {
        SkillType.math => 'Math',
        SkillType.reading => 'Words',
        SkillType.memory => 'Memory',
        SkillType.logic => 'Logic',
      };

  String get fullLabel => switch (this) {
        SkillType.math => 'Math & Numbers',
        SkillType.reading => 'Reading & Words',
        SkillType.memory => 'Memory & Focus',
        SkillType.logic => 'Logic & Puzzles',
      };

  String get gameTitle => switch (this) {
        SkillType.math => 'Rocket Math',
        SkillType.reading => 'Word Spark',
        SkillType.memory => 'Memory Matrix',
        SkillType.logic => 'Pattern Lab',
      };

  String get gameTagline => switch (this) {
        SkillType.math => 'Blast off with quick sums, comparisons & missing numbers!',
        SkillType.reading => 'Build words, crack rhymes & level up your vocabulary!',
        SkillType.memory => 'Spot the glowing tiles and tap them back from memory!',
        SkillType.logic => 'Solve shape sequences, number trails & odd-one-out puzzles!',
      };

  String get emoji => switch (this) {
        SkillType.math => '🚀',
        SkillType.reading => '📖',
        SkillType.memory => '🧠',
        SkillType.logic => '🧩',
      };

  IconData get icon => switch (this) {
        SkillType.math => Icons.rocket_launch_rounded,
        SkillType.reading => Icons.auto_stories_rounded,
        SkillType.memory => Icons.grid_view_rounded,
        SkillType.logic => Icons.extension_rounded,
      };

  Color get primaryColor => switch (this) {
        SkillType.math => AppColors.mathPrimary,
        SkillType.reading => AppColors.readingPrimary,
        SkillType.memory => AppColors.memoryPrimary,
        SkillType.logic => AppColors.logicPrimary,
      };

  Color get secondaryColor => switch (this) {
        SkillType.math => AppColors.mathSecondary,
        SkillType.reading => AppColors.readingSecondary,
        SkillType.memory => AppColors.memorySecondary,
        SkillType.logic => AppColors.logicSecondary,
      };

  Color get darkColor => switch (this) {
        SkillType.math => AppColors.mathDark,
        SkillType.reading => AppColors.readingDark,
        SkillType.memory => AppColors.memoryDark,
        SkillType.logic => AppColors.logicDark,
      };

  LinearGradient get gradient => LinearGradient(
        colors: [primaryColor, secondaryColor],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static SkillType fromId(String id) {
    return SkillType.values.firstWhere(
      (s) => s.name == id,
      orElse: () => SkillType.math,
    );
  }
}
