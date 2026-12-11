# Study Planner

A simple Flutter mobile app that helps students keep track of their **courses**, the **tasks** for each course, and their upcoming **exams**, all in one place. Data is stored locally on the phone in a SQLite relational database.

This project was built as the mobile app course project.

## Team Members

| Member | Responsibility |
| --- | --- |
| **Daniel** | Database helper, models (Course, Task, Exam), Courses screen |
| **Mohand** | Tasks screen, search and filter, Task Details screen, APK build |
| **Steven** | Exams screen, Home screen, bottom navigation, theme, README |

## Features

- **Courses:** add, edit and delete courses (name and instructor).
- **Tasks:** add, edit and delete tasks for a course, mark them as done, and search or filter them (All / Pending / Done).
- **Exams:** add, edit and delete exams for a course.
- **Home:** quick summary of pending tasks and upcoming exams.
- **Task Details:** tap a task to open its full details.
- Input validation (no empty fields), success messages, a confirmation dialog before every delete, and an empty-state message on every list.

## Screens

| Screen | Description |
| --- | --- |
| Home | Summary counts (view only) |
| Courses | List of courses with add, edit, delete |
| Tasks | List of tasks with search and filter |
| Exams | List of exams with add, edit, delete |
| Task Details | Opened by tapping a task |

Navigation uses a **bottom navigation bar** with the four main screens (Home, Courses, Tasks, Exams).

## Database

The app uses SQLite (through the `sqflite` package) with three tables linked by foreign keys.

```
Courses (id PK, name, instructor)
Tasks   (id PK, title, due_date, is_done, course_id FK -> Courses.id)
Exams   (id PK, title, exam_date, course_id FK -> Courses.id)
```

- **Courses to Tasks** is one-to-many.
- **Courses to Exams** is one-to-many.
- Both foreign keys use `ON DELETE CASCADE`, so deleting a course also deletes its tasks and exams.
- Foreign key enforcement is turned on with `PRAGMA foreign_keys = ON`.

## Tech Stack

- Flutter (Dart)
- `sqflite` for the local SQLite database
- `path` for locating the database file
- Git and GitHub for version control

## Project Structure

```
lib/
  main.dart                  App entry point, theme, bottom navigation
  models/
    course.dart
    task.dart
    exam.dart
  data/
    database_helper.dart     Creates the tables and handles CRUD
  screens/
    home_screen.dart
    courses_screen.dart
    tasks_screen.dart
    task_details_screen.dart
    exams_screen.dart
```

## How to Run

### Requirements

- Flutter SDK installed ([flutter.dev](https://flutter.dev))
- Android Studio or VS Code with the Flutter extension
- An Android emulator or a physical Android phone with USB debugging on

> The `sqflite` package does not work in a web browser. Run the app on an Android emulator or phone.

### Steps

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd study_planner
   ```
2. Install the packages:
   ```bash
   flutter pub get
   ```
3. Start an emulator or connect a phone, then run:
   ```bash
   flutter run
   ```

### Build the APK

```bash
flutter build apk
```

The APK file is created at `build/app/outputs/flutter-apk/app-release.apk`.

## Git Workflow

- Each member worked on their own branch (`member1-courses`, `member2-tasks`, `member3-exams`) and merged into `main` once their screen worked.
- Every member committed under their own name, so the commit history shows each person's contribution.
