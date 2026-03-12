import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/video_model.dart';

class VideoStorage {
  static const _kVideoListKey = 'todayonline.videos.list';
  static const _kVideoDirName = 'today_videos';

  static Future<String> getVideoDirectory() async {
    final dir = await getApplicationDocumentsDirectory();
    final videoDir = Directory('${dir.path}/$_kVideoDirName');
    if (!await videoDir.exists()) {
      await videoDir.create(recursive: true);
    }
    return videoDir.path;
  }

  static Future<List<VideoPost>> loadAllVideos() async {
    final prefs = await SharedPreferences.getInstance();
    final videosJson = prefs.getStringList(_kVideoListKey) ?? [];
    return videosJson.map((json) => VideoPost.fromJson(jsonDecode(json))).toList();
  }

  static Future<void> saveVideo(VideoPost video) async {
    final prefs = await SharedPreferences.getInstance();
    final videos = await loadAllVideos();
    final index = videos.indexWhere((v) => v.id == video.id);
    if (index >= 0) {
      videos[index] = video;
    } else {
      videos.add(video);
    }
    final videosJson = videos.map((v) => jsonEncode(v.toJson())).toList();
    await prefs.setStringList(_kVideoListKey, videosJson);
  }

  static Future<void> deleteVideo(String videoId) async {
    final prefs = await SharedPreferences.getInstance();
    final videos = await loadAllVideos();
    videos.removeWhere((v) => v.id == videoId);
    final videosJson = videos.map((v) => jsonEncode(v.toJson())).toList();
    await prefs.setStringList(_kVideoListKey, videosJson);
  }

  static Future<void> toggleLike(String videoId, String userId) async {
    final videos = await loadAllVideos();
    final video = videos.firstWhere((v) => v.id == videoId);
    final likedBy = List<String>.from(video.likedBy);
    if (likedBy.contains(userId)) {
      likedBy.remove(userId);
    } else {
      likedBy.add(userId);
    }
    final updated = video.copyWith(
      likedBy: likedBy,
      totalLikes: likedBy.length,
    );
    await saveVideo(updated);
  }

  static Future<void> addComment(String videoId, VideoComment comment) async {
    final videos = await loadAllVideos();
    final video = videos.firstWhere((v) => v.id == videoId);
    final comments = List<VideoComment>.from(video.comments)..add(comment);
    final updated = video.copyWith(comments: comments);
    await saveVideo(updated);
  }
}
