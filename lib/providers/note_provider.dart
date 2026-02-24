import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

class NoteProvider extends ChangeNotifier {
  static const _storageKey = 'smart_node_notes_v1';

  final SharedPreferences prefs;
  List<Note> _notes = [];

  NoteProvider(this.prefs);

  List<Note> get notes => List.unmodifiable(_notes);

  Future<void> loadNotes() async {
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      _notes = [];
      notifyListeners();
      return;
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _notes =
          list.map((e) => Note.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      _notes = [];
    }
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final arr = _notes.map((e) => e.toJson()).toList();
    await prefs.setString(_storageKey, jsonEncode(arr));
  }

  Future<void> addOrUpdate(Note note) async {
    final idx = _notes.indexWhere((n) => n.id == note.id);
    if (idx >= 0) {
      _notes[idx] = note;
    } else {
      _notes.insert(0, note);
    }
    await _saveToPrefs();
    notifyListeners();
  }

  Future<void> delete(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await _saveToPrefs();
    notifyListeners();
  }

  Note? getById(String id) =>
      _notes.firstWhere((n) => n.id == id, orElse: () => Note.empty(id));
}
