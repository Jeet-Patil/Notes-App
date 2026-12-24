import '../models/note.dart';

class NoteRepository {
  NoteRepository({List<Note>? initialNotes})
    : _notes = initialNotes ?? _sampleNotes();

  final List<Note> _notes;

  static List<Note> _sampleNotes() {
    return [
      Note(
        id: '1',
        title: 'App Ideas',
        content:
            'Build a simple notes app with clean Material 3 cards, easy reading, and cloud sync later on.',
        updatedAt: DateTime(2026, 12, 21, 14, 0),
      ),
      Note(
        id: '2',
        title: 'Grocery List',
        content: 'Milk, eggs, bread, apples, coffee beans, and olive oil.',
        updatedAt: DateTime(2026, 12, 24, 9, 30),
      ),
      Note(
        id: '3',
        title: 'Weekend Plans',
        content:
            'Go for a morning walk in the park, finish reading chapter 4, and call family in the evening.',
        updatedAt: DateTime(2026, 12, 23, 18, 15),
      ),
    ];
  }

  List<Note> getNotes() {
    final sortedNotes = List<Note>.from(_notes)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sortedNotes;
  }

  void addNote(Note note) {
    _notes.add(note);
  }

  void updateNote(Note updatedNote) {
    final index = _notes.indexWhere((note) => note.id == updatedNote.id);
    if (index != -1) {
      _notes[index] = updatedNote;
    }
  }

  void deleteNote(String id) {
    _notes.removeWhere((note) => note.id == id);
  }
}
