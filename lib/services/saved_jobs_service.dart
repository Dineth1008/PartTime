import 'package:shared_preferences/shared_preferences.dart';

class SavedJobsService {
  static const _key = 'parttime_saved_job_ids';

  Future<Set<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key)?.toSet() ?? <String>{};
  }

  Future<Set<String>> toggle(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key)?.toSet() ?? <String>{};
    if (saved.contains(jobId)) {
      saved.remove(jobId);
    } else {
      saved.add(jobId);
    }
    await prefs.setStringList(_key, saved.toList());
    return saved;
  }
}
