import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SocialActivityService {
  static const _likedKey = 'parttime_liked_job_ids';
  static const _commentsKey = 'parttime_job_comments';
  static const _friendsKey = 'parttime_friend_ids';
  static const _notificationsKey = 'parttime_notifications';

  Future<Map<String, dynamic>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final liked = prefs.getStringList(_likedKey)?.toSet() ?? <String>{};
    final friends = prefs.getStringList(_friendsKey)?.toSet() ?? <String>{};
    final commentsJson = prefs.getString(_commentsKey);
    final comments = commentsJson == null
        ? <String, List<String>>{}
        : Map<String, dynamic>.from(jsonDecode(commentsJson)).map(
            (key, value) => MapEntry(key, List<String>.from(value as List)),
          );
    final notificationsJson = prefs.getString(_notificationsKey);
    final notifications = notificationsJson == null
        ? <Map<String, dynamic>>[]
        : List<Map<String, dynamic>>.from(
            (jsonDecode(notificationsJson) as List).map(
              (item) => Map<String, dynamic>.from(item as Map),
            ),
          );
    return {
      'liked': liked,
      'comments': comments,
      'friends': friends,
      'notifications': notifications,
    };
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

  Future<Set<String>> toggleFriend(String friendId) async {
    final prefs = await SharedPreferences.getInstance();
    final friends = prefs.getStringList(_friendsKey)?.toSet() ?? <String>{};
    if (friends.contains(friendId)) {
      friends.remove(friendId);
    } else {
      friends.add(friendId);
    }
    await prefs.setStringList(_friendsKey, friends.toList());
    return friends;
  }

  Future<List<Map<String, dynamic>>> addNotification({
    required String title,
    required String message,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final notificationsJson = prefs.getString(_notificationsKey);
    final notifications = notificationsJson == null
        ? <Map<String, dynamic>>[]
        : List<Map<String, dynamic>>.from(
            (jsonDecode(notificationsJson) as List).map(
              (item) => Map<String, dynamic>.from(item as Map),
            ),
          );
    notifications.insert(0, {
      'title': title,
      'message': message,
      'createdAt': DateTime.now().toIso8601String(),
    });
    await prefs.setString(_notificationsKey, jsonEncode(notifications));
    return notifications;
  }

  Future<List<Map<String, dynamic>>> clearNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_notificationsKey);
    return <Map<String, dynamic>>[];
  }
}
