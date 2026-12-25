import 'package:shared_preferences/shared_preferences.dart';

class BestScoreStorage {
  static const _bestScoreKey = 'best_score';

  Future<int> load() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getInt(_bestScoreKey) ?? 0;
  }

  Future<bool> save(int score) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.setInt(_bestScoreKey, score);
  }
}
