import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_parlog/config/supabase_config.dart';
import 'package:flutter_parlog/models/round.dart';
import 'package:flutter_parlog/models/hole_score.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  bool _useSupabase = false;
  SharedPreferences? _prefs;

  // ─── Init ────────────────────────────────────────────────────────────────────

  Future<void> init() async {
    // Always init local fallback
    _prefs = await SharedPreferences.getInstance();

    // Try to init Supabase if credentials are provided
    if (SupabaseConfig.url != 'YOUR_SUPABASE_PROJECT_URL') {
      try {
        await Supabase.initialize(
          url: SupabaseConfig.url,
          // ignore: deprecated_member_use
          anonKey: SupabaseConfig.anonKey,
        );
        _useSupabase = true;
        debugPrint('✅ Connected to Supabase');
      } catch (e) {
        debugPrint('⚠️ Supabase init failed, using local storage: $e');
      }
    } else {
      debugPrint('ℹ️  No Supabase credentials — using local SharedPreferences');
    }
  }

  SupabaseClient get _db => Supabase.instance.client;

  // ─── Rounds ──────────────────────────────────────────────────────────────────

  Future<List<Round>> getRounds() async {
    if (_useSupabase) {
      return _supabaseGetRounds();
    }
    return _localGetRounds();
  }

  Future<String> insertRound(Round round) async {
    if (_useSupabase) {
      return _supabaseInsertRound(round);
    }
    return _localInsertRound(round);
  }

  Future<void> deleteRound(String roundId) async {
    if (_useSupabase) {
      return _supabaseDeleteRound(roundId);
    }
    return _localDeleteRound(roundId);
  }

  Future<List<HoleScore>> getHoleScoresForRound(String roundId) async {
    final rounds = await getRounds();
    return rounds.where((r) => r.id == roundId).firstOrNull?.holeScores ?? [];
  }

  // ─── Supabase Implementation ─────────────────────────────────────────────────

  Future<List<Round>> _supabaseGetRounds() async {
    try {
      final data = await _db
          .from('rounds')
          .select()
          .order('played_at', ascending: false);
      return (data as List<dynamic>)
          .map((e) => Round.fromMap(Map<dynamic, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      debugPrint('⚠️ Supabase getRounds failed: $e');
      return [];
    }
  }

  Future<String> _supabaseInsertRound(Round round) async {
    final id = round.id ?? 'r_${DateTime.now().millisecondsSinceEpoch}';
    final map = round.toMap();
    map['id'] = id;
    await _db.from('rounds').upsert(map);
    debugPrint('💾 Round "$id" saved to Supabase');
    return id;
  }

  Future<void> _supabaseDeleteRound(String roundId) async {
    await _db.from('rounds').delete().eq('id', roundId);
  }

  // ─── Local SharedPreferences Fallback ────────────────────────────────────────

  static const String _localKey = 'parlog_rounds_v1';

  Future<List<Round>> _localGetRounds() async {
    final s = _prefs!.getString(_localKey);
    if (s == null || s.isEmpty) return [];
    try {
      final list = jsonDecode(s) as List<dynamic>;
      final rounds = list
          .map((e) => Round.fromMap(Map<dynamic, dynamic>.from(e as Map)))
          .toList();
      rounds.sort((a, b) => b.playedAt.compareTo(a.playedAt));
      return rounds;
    } catch (e, st) {
      debugPrint('⚠️ Error reading local rounds: $e\n$st');
      return [];
    }
  }

  Future<String> _localInsertRound(Round round) async {
    final id = round.id ?? 'r_${DateTime.now().millisecondsSinceEpoch}';
    List<dynamic> list = [];
    final s = _prefs!.getString(_localKey);
    if (s != null && s.isNotEmpty) {
      try {
        list = jsonDecode(s) as List<dynamic>;
      } catch (_) {}
    }
    final map = round.toMap();
    map['id'] = id;
    list.add(map);
    await _prefs!.setString(_localKey, jsonEncode(list));
    debugPrint('💾 Round "$id" saved locally. Total: ${list.length}');
    return id;
  }

  Future<void> _localDeleteRound(String roundId) async {
    final s = _prefs!.getString(_localKey);
    if (s == null || s.isEmpty) return;
    try {
      final list = jsonDecode(s) as List<dynamic>;
      list.removeWhere((e) => (e as Map)['id']?.toString() == roundId);
      await _prefs!.setString(_localKey, jsonEncode(list));
    } catch (_) {}
  }
}
