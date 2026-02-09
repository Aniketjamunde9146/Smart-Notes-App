import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_model.dart';

class NoteService {
  static const String _storageKey = 'smart_notes';
  static late SharedPreferences _prefs;

  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Get all notes
  static Future<List<Note>> getAllNotes() async {
    final jsonString = _prefs.getString(_storageKey);
    if (jsonString == null) return [];

    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => Note.fromJson(json as Map<String, dynamic>)).toList();
  }

  // Save note
  static Future<void> saveNote(Note note) async {
    final allNotes = await getAllNotes();
    final index = allNotes.indexWhere((n) => n.id == note.id);

    if (index != -1) {
      allNotes[index] = note;
    } else {
      allNotes.insert(0, note);
    }

    await _saveNotes(allNotes);
  }

  // Delete note
  static Future<void> deleteNote(String id) async {
    final allNotes = await getAllNotes();
    allNotes.removeWhere((note) => note.id == id);
    await _saveNotes(allNotes);
  }

  // Archive note
  static Future<void> toggleArchive(String id) async {
    final allNotes = await getAllNotes();
    final index = allNotes.indexWhere((n) => n.id == id);
    if (index != -1) {
      allNotes[index] = allNotes[index].copyWith(
        isArchived: !allNotes[index].isArchived,
      );
      await _saveNotes(allNotes);
    }
  }

  // Pin note
  static Future<void> togglePin(String id) async {
    final allNotes = await getAllNotes();
    final index = allNotes.indexWhere((n) => n.id == id);
    if (index != -1) {
      allNotes[index] = allNotes[index].copyWith(
        isPinned: !allNotes[index].isPinned,
      );
      // Move pinned note to top
      final pinned = allNotes.removeAt(index);
      allNotes.insert(0, pinned);
      await _saveNotes(allNotes);
    }
  }

  // Search notes
  static Future<List<Note>> searchNotes(String query) async {
    final allNotes = await getAllNotes();
    return allNotes.where((note) {
      final matchesTitle = note.title.toLowerCase().contains(query.toLowerCase());
      final matchesContent = note.content.toLowerCase().contains(query.toLowerCase());
      return matchesTitle || matchesContent;
    }).toList();
  }

  // Get notes by tag
  static Future<List<Note>> getNotesByTag(String tag) async {
    final allNotes = await getAllNotes();
    if (tag == 'All') return allNotes;
    return allNotes.where((note) => note.tag == tag).toList();
  }

  // Get archived notes
  static Future<List<Note>> getArchivedNotes() async {
    final allNotes = await getAllNotes();
    return allNotes.where((note) => note.isArchived).toList();
  }

  // Get pinned notes
  static Future<List<Note>> getPinnedNotes() async {
    final allNotes = await getAllNotes();
    return allNotes.where((note) => note.isPinned && !note.isArchived).toList();
  }

  // Private helper to save notes
  static Future<void> _saveNotes(List<Note> notes) async {
    final jsonString = jsonEncode(notes.map((n) => n.toJson()).toList());
    await _prefs.setString(_storageKey, jsonString);
  }

  // Clear all notes (for reset)
  static Future<void> clearAllNotes() async {
    await _prefs.remove(_storageKey);
  }
}