# Notes App

A simple, beginner-friendly Android notes app built with Flutter and Material 3.

It currently runs front-end only using an in-memory repository, structured so storage can be swapped for persistent or cloud storage (such as Firebase) later.

## Screenshots

| Home (with notes) | Home (empty) | New note | Edit note |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/home_notes.jpeg" alt="Home screen showing three note cards" width="180" /> | <img src="docs/screenshots/home_empty.jpeg" alt="Home screen empty state" width="180" /> | <img src="docs/screenshots/new_note.jpeg" alt="New note editor screen" width="180" /> | <img src="docs/screenshots/edit_note.jpeg" alt="Edit note editor screen" width="180" /> |

## Features

- **Notes list:** Displays notes as full-width Material 3 cards sorted newest first, with an empty state when no notes exist.
- **Create & edit notes:** Dedicated editor screen for adding new notes and editing existing ones.
- **Validation & auto-save:** Prevents saving completely empty notes with the **Save** button. Navigating back (app bar back arrow or system back) automatically saves changes when a note has content and was modified, without changing the timestamp of unchanged notes or overwriting an existing note if cleared.
- **Swipe to delete with Undo:** Swipe a note card left or right to delete it, with a 4-second **Undo** snackbar to restore it.
- **Search:** Live, case-insensitive filtering across note titles and content, with a clear button and a **No matching notes** state.
- **Light & dark themes:** Automatically follows the device theme (`ThemeMode.system`) using Material 3 color schemes generated from an indigo seed color.
- **Sample data:** Ships with three sample notes on launch.

## Current Limitations

- **Android only** for now.
- **In-memory storage only:** Notes are stored in memory inside `NoteRepository` and reset when the app restarts. No backend or local database is connected yet.

## Tech Stack

- **Flutter** with **Material 3** (`material_ui`)
- **Dart** (`^3.14.4`)
- **State management:** `setState`
- **Target platform:** Android (`com.jeet.notes_app`, Java 17)

## Project Structure

```text
lib/
├── main.dart                     # App entry point and light/dark Material 3 themes
├── models/
│   └── note.dart                 # Note data model
├── data/
│   └── note_repository.dart      # In-memory repository with sample notes and CRUD methods
└── screens/
    ├── home_screen.dart          # Notes list, search, empty states, and swipe-to-delete
    └── note_editor_screen.dart   # Create/edit screen with validation and back auto-save
test/
└── widget_test.dart              # Unit and widget tests
docs/
└── screenshots/                  # App screenshots shown in this README
AGENTS.md                         # Project conventions and design rules
```

## Getting Started

### Prerequisites

- Flutter SDK (with Dart `^3.14.4`)
- Android SDK with an emulator or physical Android device
- Java 17

### Run Locally

1. Clone the repository:

   ```bash
   git clone https://github.com/Jeet-Patil/Notes-App.git
   cd Notes-App
   ```

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Run on a connected Android device or emulator:

   ```bash
   flutter run
   ```

## Checks & Tests

Run static analysis:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

## Conventions

See [AGENTS.md](AGENTS.md) for architecture, state management, and Material 3 design rules used in this repository.
