enum ChallengeType { scenario, findMistake }

class ScenarioChallenge {
  final String id;
  final int requiredLevel; // 1..5
  final int requiredCompletedMissions; // 0 = immediately open from starter topic
  final String topicTag;
  final String title;
  final String scenario;
  final String question;
  final List<String> expectedKeywords;
  final List<String> rubricPoints;
  final String sampleAnswer;
  final int rewardCoins;
  final int rewardGems;

  const ScenarioChallenge({
    required this.id,
    required this.requiredLevel,
    required this.requiredCompletedMissions,
    required this.topicTag,
    required this.title,
    required this.scenario,
    required this.question,
    required this.expectedKeywords,
    required this.rubricPoints,
    required this.sampleAnswer,
    this.rewardCoins = 60,
    this.rewardGems = 5,
  });
}

class MistakeLine {
  final String label;
  final String content;

  const MistakeLine({
    required this.label,
    required this.content,
  });
}

class FindMistakeChallenge {
  final String id;
  final int requiredLevel;
  final int requiredCompletedMissions;
  final String topicTag;
  final String title;
  final String contextHint;
  final List<MistakeLine> lines;
  final int mistakeIndex;
  final String explanation;
  final String fixSuggestion;
  final int rewardCoins;
  final int rewardGems;

  const FindMistakeChallenge({
    required this.id,
    required this.requiredLevel,
    required this.requiredCompletedMissions,
    required this.topicTag,
    required this.title,
    required this.contextHint,
    required this.lines,
    required this.mistakeIndex,
    required this.explanation,
    required this.fixSuggestion,
    this.rewardCoins = 50,
    this.rewardGems = 4,
  });
}
