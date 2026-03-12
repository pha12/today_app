class VideoPost {
  final String id;
  final String userId;
  final String username;
  final String? profilePhotoPath;
  final String videoPath;
  final String? thumbnailPath;
  final String description;
  final String status;
  final DateTime createdAt;
  final List<String> likedBy;
  final List<VideoComment> comments;
  final int followers;
  final int following;
  final int totalLikes;

  VideoPost({
    required this.id,
    required this.userId,
    required this.username,
    this.profilePhotoPath,
    required this.videoPath,
    this.thumbnailPath,
    required this.description,
    required this.status,
    required this.createdAt,
    List<String>? likedBy,
    List<VideoComment>? comments,
    this.followers = 0,
    this.following = 0,
    this.totalLikes = 0,
  })  : likedBy = likedBy ?? [],
        comments = comments ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'username': username,
        'profilePhotoPath': profilePhotoPath,
        'videoPath': videoPath,
        'thumbnailPath': thumbnailPath,
        'description': description,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'likedBy': likedBy,
        'comments': comments.map((c) => c.toJson()).toList(),
        'followers': followers,
        'following': following,
        'totalLikes': totalLikes,
      };

  factory VideoPost.fromJson(Map<String, dynamic> json) {
    return VideoPost(
      id: json['id'] as String,
      userId: json['userId'] as String,
      username: json['username'] as String,
      profilePhotoPath: json['profilePhotoPath'] as String?,
      videoPath: json['videoPath'] as String,
      thumbnailPath: json['thumbnailPath'] as String?,
      description: json['description'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      likedBy: (json['likedBy'] as List<dynamic>?)?.cast<String>() ?? [],
      comments: (json['comments'] as List<dynamic>?)
              ?.map((c) => VideoComment.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
      followers: json['followers'] as int? ?? 0,
      following: json['following'] as int? ?? 0,
      totalLikes: json['totalLikes'] as int? ?? 0,
    );
  }

  VideoPost copyWith({
    String? id,
    String? userId,
    String? username,
    String? profilePhotoPath,
    String? videoPath,
    String? thumbnailPath,
    String? description,
    String? status,
    DateTime? createdAt,
    List<String>? likedBy,
    List<VideoComment>? comments,
    int? followers,
    int? following,
    int? totalLikes,
  }) {
    return VideoPost(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      profilePhotoPath: profilePhotoPath ?? this.profilePhotoPath,
      videoPath: videoPath ?? this.videoPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      likedBy: likedBy ?? this.likedBy,
      comments: comments ?? this.comments,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      totalLikes: totalLikes ?? this.totalLikes,
    );
  }
}

class VideoComment {
  final String id;
  final String userId;
  final String username;
  final String text;
  final DateTime createdAt;

  VideoComment({
    required this.id,
    required this.userId,
    required this.username,
    required this.text,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'username': username,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  factory VideoComment.fromJson(Map<String, dynamic> json) {
    return VideoComment(
      id: json['id'] as String,
      userId: json['userId'] as String,
      username: json['username'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
