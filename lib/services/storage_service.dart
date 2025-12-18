import 'dart:convert';

import 'package:offline_music_player/models/playlist_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _playlistsKey = 'playlists';
  static const String _lastPlayedKey = 'last_played';
  static const String _shuffleKey = 'shuffle_enabled';
  static const String _repeatKey = 'repeat_mode';
  static const String _volumeKey = 'volume';

  static const String _speedKey = 'playback_speed';
  static const String _recentlyPlayedKey = 'recently_played';
  static const String _playbackPositionsKey = 'playback_positions';

  Future<void> savePlaylists(List<PlaylistModel> playlists) async {
    final prefs = await SharedPreferences.getInstance();
    final playlistsJson = playlists.map((p) => p.toJson()).toList();
    await prefs.setString(_playlistsKey, json.encode(playlistsJson));
  }

  Future<List<PlaylistModel>> getPlaylists() async {
    final prefs = await SharedPreferences.getInstance();
    final playlistsString = prefs.getString(_playlistsKey);

    if (playlistsString != null) {
      final List<dynamic> playlistsJson = json.decode(playlistsString);
      return playlistsJson
          .map(
            (jsonItem) =>
                PlaylistModel.fromJson(jsonItem as Map<String, dynamic>),
          )
          .toList();
    }

    return [];
  }

  Future<void> saveLastPlayed(String songId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastPlayedKey, songId);
  }

  Future<String?> getLastPlayed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastPlayedKey);
  }

  Future<void> saveShuffleState(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_shuffleKey, enabled);
  }

  Future<bool> getShuffleState() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_shuffleKey) ?? false;
  }

  // 0: off, 1: all, 2: one
  Future<void> saveRepeatMode(int mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_repeatKey, mode);
  }

  Future<int> getRepeatMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_repeatKey) ?? 0;
  }

  Future<void> saveVolume(double volume) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_volumeKey, volume);
  }

  Future<double> getVolume() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_volumeKey) ?? 1.0;
  }

  Future<void> saveSpeed(double speed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_speedKey, speed);
  }

  Future<double> getSpeed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_speedKey) ?? 1.0;
  }

  Future<List<String>> getRecentlyPlayed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recentlyPlayedKey) ?? [];
  }

  Future<void> addRecentlyPlayed(String songId, {int limit = 20}) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_recentlyPlayedKey) ?? [];

    list.remove(songId);
    list.insert(0, songId);

    if (list.length > limit) {
      list.removeRange(limit, list.length);
    }

    await prefs.setStringList(_recentlyPlayedKey, list);
  }

  Future<void> clearRecentlyPlayed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentlyPlayedKey);
  }

  Future<void> savePlaybackPosition(String songId, Duration position) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_playbackPositionsKey);

    final Map<String, dynamic> map = raw != null
        ? (json.decode(raw) as Map<String, dynamic>)
        : {};

    map[songId] = position.inMilliseconds;

    await prefs.setString(_playbackPositionsKey, json.encode(map));
  }

  Future<Duration> getPlaybackPosition(String songId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_playbackPositionsKey);
    if (raw == null) return Duration.zero;

    final Map<String, dynamic> map = json.decode(raw) as Map<String, dynamic>;
    final value = map[songId];

    if (value is int) {
      return Duration(milliseconds: value);
    }

    return Duration.zero;
  }
}
