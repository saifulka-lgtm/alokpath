import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/knowledge/domain/review_note.dart';

/// মতামত ফোনের SharedPreferences-এ জমা রাখে।
class SharedPrefsReviewNoteStore implements ReviewNoteStore {
  static const String _key = 'knowledge_review_notes_v1';

  @override
  Future<Map<String, ReviewNote>> loadAll() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return decodeReviewNotes(prefs.getString(_key));
  }

  @override
  Future<void> save(String entryId, ReviewNote? note) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, ReviewNote> all = decodeReviewNotes(prefs.getString(_key));
    if (note == null) {
      all.remove(entryId);
    } else {
      all[entryId] = note;
    }
    await prefs.setString(_key, encodeReviewNotes(all));
  }
}