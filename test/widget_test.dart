import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notes_app/data/note_repository.dart';
import 'package:notes_app/main.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/screens/home_screen.dart';

void main() {
  testWidgets('Displays Notes app bar, sample note cards newest first, and FAB', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(3));
    expect(find.text('Grocery List'), findsOneWidget);
    expect(find.text('Weekend Plans'), findsOneWidget);
    expect(find.text('App Ideas'), findsOneWidget);
    expect(find.text('Dec 24, 2026'), findsOneWidget);
    expect(find.text('Dec 23, 2026'), findsOneWidget);
    expect(find.text('Dec 21, 2026'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    final groceryY = tester.getTopLeft(find.text('Grocery List')).dy;
    final weekendY = tester.getTopLeft(find.text('Weekend Plans')).dy;
    final ideasY = tester.getTopLeft(find.text('App Ideas')).dy;
    expect(groceryY, lessThan(weekendY));
    expect(weekendY, lessThan(ideasY));
  });

  testWidgets('Displays empty state when there are no notes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(repository: NoteRepository(initialNotes: [])),
      ),
    );

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.byType(Card), findsNothing);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('Adds a new note from the editor', (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('New Note'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Meeting Notes',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Note content'),
      'Discuss release schedule and next sprint tasks.',
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(4));
    expect(find.text('Meeting Notes'), findsOneWidget);
    expect(
      find.text('Discuss release schedule and next sprint tasks.'),
      findsOneWidget,
    );
  });

  testWidgets('Edits an existing note when tapping its card', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    await tester.tap(find.text('Grocery List'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Note'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Updated Grocery List',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Note content'),
      'Milk, eggs, sourdough bread, and strawberries.',
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(3));
    expect(find.text('Updated Grocery List'), findsOneWidget);
    expect(
      find.text('Milk, eggs, sourdough bread, and strawberries.'),
      findsOneWidget,
    );
    expect(find.text('Grocery List'), findsNothing);
  });

  testWidgets('Does not save when both title and content are empty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('New Note'), findsOneWidget);
    expect(find.text('Please enter a title or content.'), findsOneWidget);
  });

  test('NoteRepository.deleteNote removes only the matching note', () {
    final repository = NoteRepository();
    expect(repository.getNotes().length, 3);

    repository.deleteNote('2');
    final notesAfterDelete = repository.getNotes();
    expect(notesAfterDelete.length, 2);
    expect(notesAfterDelete.any((note) => note.id == '2'), isFalse);

    repository.deleteNote('does-not-exist');
    expect(repository.getNotes().length, 2);
  });

  testWidgets('Auto-saves new note when pressing app bar back arrow', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Back Saved Note',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Note content'),
      'Saved automatically on back.',
    );

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(4));
    expect(find.text('Back Saved Note'), findsOneWidget);
    expect(find.text('Saved automatically on back.'), findsOneWidget);
  });

  testWidgets('Auto-saves edited note on system back', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    await tester.tap(find.text('Weekend Plans'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Note content'),
      'Updated weekend plans via system back.',
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Updated weekend plans via system back.'), findsOneWidget);
  });

  testWidgets('Does not auto-save empty new note on back', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(3));
    expect(find.text('Please enter a title or content.'), findsNothing);
  });

  testWidgets('Does not update unchanged existing note on back', (
    WidgetTester tester,
  ) async {
    final repository = NoteRepository();
    final originalAppIdeasDate = repository
        .getNotes()
        .firstWhere((note) => note.id == '1')
        .updatedAt;

    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(repository: repository)),
    );

    await tester.tap(find.text('App Ideas'));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    final appIdeasAfterBack = repository
        .getNotes()
        .firstWhere((note) => note.id == '1');
    expect(appIdeasAfterBack.updatedAt, originalAppIdeasDate);

    final groceryY = tester.getTopLeft(find.text('Grocery List')).dy;
    final ideasY = tester.getTopLeft(find.text('App Ideas')).dy;
    expect(groceryY, lessThan(ideasY));
  });

  testWidgets('Does not overwrite existing note when cleared and going back', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    await tester.tap(find.text('Grocery List'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Title'), '');
    await tester.enterText(find.widgetWithText(TextField, 'Note content'), '');

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Grocery List'), findsOneWidget);
    expect(
      find.text('Milk, eggs, bread, apples, coffee beans, and olive oil.'),
      findsOneWidget,
    );
  });

  testWidgets('Swiping a note deletes it and Undo restores it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    await tester.drag(
      find.byKey(const ValueKey('2')),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('Grocery List'), findsNothing);
    expect(find.byType(Card), findsNWidgets(2));
    expect(find.text('Note deleted'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(find.text('Grocery List'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(3));
  });

  testWidgets('Delete SnackBar disappears after about 4 seconds', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    await tester.drag(
      find.byKey(const ValueKey('2')),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('Note deleted'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('Note deleted'), findsNothing);
    expect(find.text('Undo'), findsNothing);
    expect(find.text('Grocery List'), findsNothing);
  });

  testWidgets('Search filters by title and content ignoring case', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    final searchField = find.widgetWithText(TextField, 'Search notes');

    // Match by title, ignoring case.
    await tester.enterText(searchField, 'grocery');
    await tester.pump();
    expect(find.byType(Card), findsOneWidget);
    expect(find.text('Grocery List'), findsOneWidget);
    expect(find.text('Weekend Plans'), findsNothing);

    // Match by content, ignoring case.
    await tester.enterText(searchField, 'CHAPTER 4');
    await tester.pump();
    expect(find.byType(Card), findsOneWidget);
    expect(find.text('Weekend Plans'), findsOneWidget);
    expect(find.text('Grocery List'), findsNothing);

    // No match state.
    await tester.enterText(searchField, 'zzzznotfound');
    await tester.pump();
    expect(find.byType(Card), findsNothing);
    expect(find.text('No matching notes'), findsOneWidget);

    // Clear search restores all notes.
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.byType(Card), findsNWidgets(3));
    expect(find.text('No matching notes'), findsNothing);
  });

  testWidgets('Editing, deleting, and undo work while searching', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    final searchField = find.widgetWithText(TextField, 'Search notes');
    await tester.enterText(searchField, 'coffee');
    await tester.pump();

    expect(find.byType(Card), findsOneWidget);
    expect(find.text('Grocery List'), findsOneWidget);

    // Edit while searching.
    await tester.tap(find.text('Grocery List'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Updated Groceries',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(Card), findsOneWidget);
    expect(find.text('Updated Groceries'), findsOneWidget);

    // Delete while searching.
    await tester.drag(
      find.byKey(const ValueKey('2')),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Card), findsNothing);
    expect(find.text('No matching notes'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    // Undo while searching restores the edited note in the filtered list.
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(find.byType(Card), findsOneWidget);
    expect(find.text('Updated Groceries'), findsOneWidget);
  });

  testWidgets('Note card with short text spans full available width', (
    WidgetTester tester,
  ) async {
    final repository = NoteRepository(
      initialNotes: [
        Note(
          id: 'short',
          title: 'Hi',
          content: 'Ok',
          updatedAt: DateTime(2026, 12, 24, 10, 0),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(repository: repository)),
    );

    final listViewWidth = tester.getSize(find.byType(ListView)).width;
    final cardWidth = tester.getSize(find.byType(Card)).width;
    // ListView has EdgeInsets.all(16), so horizontal padding is 32.
    expect(cardWidth, listViewWidth - 32);
  });
}
