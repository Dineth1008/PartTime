import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SocialActivityService {
  static const _likedKey = 'parttime_liked_job_ids';
  static const _commentsKey = 'parttime_job_comments';

  Future<Map<String, dynamic>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final liked = prefs.getStringList(_likedKey)?.toSet() ?? <String>{};
    final commentsJson = prefs.getString(_commentsKey);
    final comments = commentsJson == null
        ? <String, List<String>>{}
        : Map<String, dynamic>.from(jsonDecode(commentsJson)).map(
            (key, value) => MapEntry(key, List<String>.from(value as List)),
          );
    return {'liked': liked, 'comments': comments};
  }

  Future<Set<String>> toggleLike(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    final liked = prefs.getStringList(_likedKey)?.toSet() ?? <String>{};
    if (liked.contains(jobId)) {
      liked.remove(jobId);
    } else {
      liked.add(jobId);
    }
    await prefs.setStringList(_likedKey, liked.toList());
    return liked;
  }

  Future<Map<String, List<String>>> addComment(
    String jobId,
    String comment,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final commentsJson = prefs.getString(_commentsKey);
    final comments = commentsJson == null
        ? <String, List<String>>{}
        : Map<String, dynamic>.from(jsonDecode(commentsJson)).map(
            (key, value) => MapEntry(key, List<String>.from(value as List)),
          );
    comments.putIfAbsent(jobId, () => <String>[]).add(comment);
    await prefs.setString(_commentsKey, jsonEncode(comments));
    return comments;
  }
}
