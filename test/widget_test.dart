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

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    expect(find.byType(Card), findsNWidgets(3));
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
}
