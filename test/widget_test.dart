import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notes_app/data/note_repository.dart';
import 'package:notes_app/main.dart';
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
}
