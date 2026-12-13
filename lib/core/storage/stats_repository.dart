import 'package:shared_preferences/shared_preferences.dart';
import '../models/backgammon_models.dart';

class StatsRepository {
  static const _gamesKey = 'nard_games_played_v1';
  static const _winsKey = 'nard_wins_v1';
  static const _lossesKey = 'nard_losses_v1';
  static const _gammonsKey = 'nard_gammons_v1';
  static const _backgammonsKey = 'nard_backgammons_v1';
  static const _mutedKey = 'nard_sound_muted_v1';

  Future<PlayerStats> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    return PlayerStats(
      gamesPlayed: prefs.getInt(_gamesKey) ?? 0,
      wins: prefs.getInt(_winsKey) ?? 0,
      losses: prefs.getInt(_lossesKey) ?? 0,
      gammons: prefs.getInt(_gammonsKey) ?? 0,
      backgammons: prefs.getInt(_backgammonsKey) ?? 0,
    );
  }

  Future<void> saveStats(PlayerStats stats) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_gamesKey, stats.gamesPlayed);
    await prefs.setInt(_winsKey, stats.wins);
    await prefs.setInt(_lossesKey, stats.losses);
    await prefs.setInt(_gammonsKey, stats.gammons);
    await prefs.setInt(_backgammonsKey, stats.backgammons);
  }

  Future<bool> loadMuted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_mutedKey) ?? false;
  }

  Future<void> saveMuted(bool muted) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_mutedKey, muted);
  }
}
