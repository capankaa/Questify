class PostmortemItem {
  final String id;
  final String authorName;
  final bool isAnonymous;
  final String roleApplied;
  final String stage;
  final String failureReason;
  final String solution;
  final int upvotes;
  final bool isUpvoted;
  final bool isBookmarked;
  final DateTime createdAt;

  const PostmortemItem({
    required this.id,
    required this.authorName,
    required this.isAnonymous,
    required this.roleApplied,
    required this.stage,
    required this.failureReason,
    required this.solution,
    required this.upvotes,
    this.isUpvoted = false,
    this.isBookmarked = false,
    required this.createdAt,
  });

  String get displayAuthor => isAnonymous ? 'Mahasiswa Anonim' : authorName;

  PostmortemItem copyWith({
    String? id,
    String? authorName,
    bool? isAnonymous,
    String? roleApplied,
    String? stage,
    String? failureReason,
    String? solution,
    int? upvotes,
    bool? isUpvoted,
    bool? isBookmarked,
    DateTime? createdAt,
  }) {
    return PostmortemItem(
      id: id ?? this.id,
      authorName: authorName ?? this.authorName,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      roleApplied: roleApplied ?? this.roleApplied,
      stage: stage ?? this.stage,
      failureReason: failureReason ?? this.failureReason,
      solution: solution ?? this.solution,
      upvotes: upvotes ?? this.upvotes,
      isUpvoted: isUpvoted ?? this.isUpvoted,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorName': authorName,
      'isAnonymous': isAnonymous,
      'roleApplied': roleApplied,
      'stage': stage,
      'failureReason': failureReason,
      'solution': solution,
      'upvotes': upvotes,
      'isUpvoted': isUpvoted,
      'isBookmarked': isBookmarked,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PostmortemItem.fromJson(Map<String, dynamic> json) {
    return PostmortemItem(
      id: json['id'] as String,
      authorName: json['authorName'] as String,
      isAnonymous: json['isAnonymous'] as bool? ?? false,
      roleApplied: json['roleApplied'] as String,
      stage: json['stage'] as String,
      failureReason: json['failureReason'] as String,
      solution: json['solution'] as String,
      upvotes: json['upvotes'] as int? ?? 0,
      isUpvoted: json['isUpvoted'] as bool? ?? false,
      isBookmarked: json['isBookmarked'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
