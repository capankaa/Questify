enum MissionStatus {
  locked,
  active,
  completed;

  String toJson() => name;

  static MissionStatus fromJson(String value) {
    return MissionStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MissionStatus.locked,
    );
  }
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  Map<String, dynamic> toJson() => {
    'question': question,
    'options': options,
    'correctIndex': correctIndex,
    'explanation': explanation,
  };

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'] as String,
      options: List<String>.from(json['options'] as List),
      correctIndex: json['correctIndex'] as int? ?? 0,
      explanation: json['explanation'] as String? ?? '',
    );
  }
}

class Mission {
  final String id;
  final int order; // 1..15 overall node order
  final int groupOrder; // 1..5 chapter/case-study group
  final int partOrder; // 1..3 sub-mission part
  final int arenaIndex; // 0..4 battle arena biome
  final String arenaName;
  final String title;
  final String estimatedDuration;
  final int xpReward;
  final String description;
  final List<String> learningMaterial;
  final List<QuizQuestion> quizQuestions;
  final List<String> requirements;
  final List<bool> checkedRequirements;
  final MissionStatus status;
  final String? submissionUrl;
  final String? processNotes;
  final DateTime? completedAt;

  const Mission({
    required this.id,
    required this.order,
    this.groupOrder = 1,
    this.partOrder = 1,
    this.arenaIndex = 0,
    this.arenaName = 'Lembah Pemula',
    required this.title,
    required this.estimatedDuration,
    required this.xpReward,
    required this.description,
    this.learningMaterial = const [],
    this.quizQuestions = const [],
    required this.requirements,
    required this.checkedRequirements,
    required this.status,
    this.submissionUrl,
    this.processNotes,
    this.completedAt,
  });

  bool get isCaseStudySubmitted =>
      submissionUrl != null && submissionUrl!.trim().isNotEmpty;

  Mission copyWith({
    String? id,
    int? order,
    int? groupOrder,
    int? partOrder,
    int? arenaIndex,
    String? arenaName,
    String? title,
    String? estimatedDuration,
    int? xpReward,
    String? description,
    List<String>? learningMaterial,
    List<QuizQuestion>? quizQuestions,
    List<String>? requirements,
    List<bool>? checkedRequirements,
    MissionStatus? status,
    String? submissionUrl,
    String? processNotes,
    DateTime? completedAt,
    bool clearSubmission = false,
  }) {
    return Mission(
      id: id ?? this.id,
      order: order ?? this.order,
      groupOrder: groupOrder ?? this.groupOrder,
      partOrder: partOrder ?? this.partOrder,
      arenaIndex: arenaIndex ?? this.arenaIndex,
      arenaName: arenaName ?? this.arenaName,
      title: title ?? this.title,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      xpReward: xpReward ?? this.xpReward,
      description: description ?? this.description,
      learningMaterial: learningMaterial ?? this.learningMaterial,
      quizQuestions: quizQuestions ?? this.quizQuestions,
      requirements: requirements ?? this.requirements,
      checkedRequirements: checkedRequirements ?? this.checkedRequirements,
      status: status ?? this.status,
      submissionUrl: clearSubmission
          ? null
          : (submissionUrl ?? this.submissionUrl),
      processNotes: clearSubmission
          ? null
          : (processNotes ?? this.processNotes),
      completedAt: clearSubmission ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order': order,
      'groupOrder': groupOrder,
      'partOrder': partOrder,
      'arenaIndex': arenaIndex,
      'arenaName': arenaName,
      'title': title,
      'estimatedDuration': estimatedDuration,
      'xpReward': xpReward,
      'description': description,
      'learningMaterial': learningMaterial,
      'quizQuestions': quizQuestions.map((q) => q.toJson()).toList(),
      'requirements': requirements,
      'checkedRequirements': checkedRequirements,
      'status': status.toJson(),
      'submissionUrl': submissionUrl,
      'processNotes': processNotes,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory Mission.fromJson(Map<String, dynamic> json) {
    final reqs = List<String>.from(json['requirements'] as List);
    final checkedRaw = json['checkedRequirements'] as List?;
    final checked = checkedRaw != null
        ? List<bool>.from(checkedRaw)
        : List<bool>.filled(reqs.length, false);
    final matRaw = json['learningMaterial'] as List?;
    final quizRaw = json['quizQuestions'] as List?;

    return Mission(
      id: json['id'] as String,
      order: json['order'] as int,
      groupOrder: json['groupOrder'] as int? ?? 1,
      partOrder: json['partOrder'] as int? ?? 1,
      arenaIndex: json['arenaIndex'] as int? ?? 0,
      arenaName: json['arenaName'] as String? ?? 'Lembah Pemula',
      title: json['title'] as String,
      estimatedDuration: json['estimatedDuration'] as String,
      xpReward: json['xpReward'] as int? ?? 100,
      description: json['description'] as String,
      learningMaterial: matRaw != null ? List<String>.from(matRaw) : const [],
      quizQuestions: quizRaw != null
          ? quizRaw
                .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
                .toList()
          : const [],
      requirements: reqs,
      checkedRequirements: checked,
      status: MissionStatus.fromJson(json['status'] as String),
      submissionUrl: json['submissionUrl'] as String?,
      processNotes: json['processNotes'] as String?,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
    );
  }
}
