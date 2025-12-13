# 📝 Flutter To-Do App with Local Database & Notifications

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-07405E?style=for-the-badge&logo=sqlite&logoColor=white)

**A full-featured task management app with local persistence and instant notifications**

[Features](#-features) • [Installation](#-installation) • [Usage](#-usage) • [Architecture](#-architecture) • [Contributing](#-contributing)

</div>

---

## 📱 About

A modern Flutter to-do application that demonstrates best practices in mobile app development. The app provides a complete task management system with **SQLite** for local data persistence and **flutter_local_notifications** for instant user feedback. Built with clean architecture principles and a focus on reliability and user experience.

### 🎯 Key Highlights

- ✅ Full CRUD operations with SQLite database
- 🔔 Instant notifications for all task actions
- 📅 Optional due date and time support
- 🔍 Real-time search functionality
- 💾 Complete data persistence across app restarts
- 🎨 Clean Material Design UI
- 🏗️ Well-structured, maintainable codebase

---

## 🚀 Features

### ✅ Task Management
- **Create** new tasks with optional due dates
- **Edit** task titles and due dates/times
- **Mark** tasks as completed with instant feedback
- **Delete** tasks with confirmation
- **Search** tasks by title in real-time

### 💾 Local Persistence
- **SQLite** database integration using `sqflite`
- All tasks persist after app restart
- Database is the single source of truth
- Automatic data refresh after every operation

### 🔔 Instant Notifications
- Notification when a task is **added** ✅
- Notification when a task is **completed** 🎉
- Notification when a task is **deleted** 🗑️
- Centralized notification service for consistency

### 📅 Date & Time Support
- Optional due date and time picker
- Editable in the task dialog
- Graceful handling when no date is set
- Uses `intl` package for date formatting

### 🎨 User Interface
- Clean Material Design
- Floating search bar
- Empty state with helpful message
- Bottom input bar for quick task entry
- Date picker integration
- Smooth animations and transitions

---

## 📦 Installation

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code with Flutter extensions
- An Android or iOS device/emulator

### Steps

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/flutter-todo-app.git
cd flutter-todo-app
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run the app**
```bash
flutter run
```

### Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  sqflite: ^2.3.0
  path: ^1.8.3
  intl: ^0.19.0
  flutter_local_notifications: ^17.0.0
```

---

## 🎮 Usage

### Adding a Task
1. Type your task in the bottom input field
2. (Optional) Tap the calendar icon to set a due date/time
3. Tap the **+** button
4. Receive instant notification confirming task creation

### Editing a Task
1. Tap on any task item
2. Edit the title in the dialog
3. Change the due date/time if needed
4. Tap **Ok** to save changes

### Completing a Task
1. Tap the checkbox next to any task
2. Task is marked as complete with strikethrough
3. Receive completion notification

### Deleting a Task
1. Tap the trash icon on any task
2. Task is removed from the database
3. Receive deletion notification

### Searching Tasks
1. Tap the search icon in the app bar
2. Type to filter tasks in real-time
3. Results update instantly from the database

---

## 🏗️ Architecture

### Project Structure

```
lib/
│
├── constants/
│   └── color.dart              # Color palette and theme constants
│
├── model/
│   └── todo.dart               # ToDo data model with JSON serialization
│
├── db/
│   └── todo_database.dart      # SQLite database operations (CRUD)
│
├── services/
│   └── notification_service.dart  # Centralized notification management
│
├── widgets/
│   └── todo_item.dart          # Reusable task item widget
│
└── screens/
    └── home.dart               # Main screen with all UI logic
```

### Database Design

**Table: `todos`**

| Column | Type | Description |
|--------|------|-------------|
| `id` | TEXT | Primary key (UUID) |
| `title` | TEXT | Task title |
| `isDone` | INTEGER | Completion status (0 or 1) |
| `dueDateTime` | INTEGER | Unix timestamp (nullable) |

### Data Flow

```
┌─────────────┐
│   UI Event  │ (Add/Edit/Delete/Complete)
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  Database   │ (SQLite - Single Source of Truth)
│   Update    │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   Reload    │ (Fetch all tasks from DB)
│    Tasks    │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  Update UI  │ (setState with fresh data)
└─────────────┘
       │
       ▼
┌─────────────┐
│ Notification│ (Show instant feedback)
└─────────────┘
```

**Key Principle:** The database is always the single source of truth. Every operation updates the database first, then reloads the entire task list.

### Core Components

#### 1. **ToDo Model** (`model/todo.dart`)
```dart
class ToDo {
  String id;
  String title;
  bool isDone;
  DateTime? dueDateTime;
  
  // JSON serialization methods
  Map<String, dynamic> toMap();
  factory ToDo.fromMap(Map<String, dynamic> map);
}
```

#### 2. **Database Service** (`db/todo_database.dart`)
```dart
class TodoDatabase {
  Future<Database> database();           // Get DB instance
  Future<void> insertTodo(ToDo todo);    // Create
  Future<List<ToDo>> getAllTodos();      // Read
  Future<void> updateTodo(ToDo todo);    // Update
  Future<void> deleteTodo(String id);    // Delete
}
```

#### 3. **Notification Service** (`services/notification_service.dart`)
```dart
class NotificationService {
  Future<void> initialize();
  Future<void> showNotification(String title, String body);
}
```

---

## 🔔 Notification Strategy

### Why Instant Notifications?

This app uses **instant notifications** rather than scheduled notifications due to Android 12+ restrictions on exact alarms. This approach provides:

- ✅ **Reliability**: Works without special permissions
- ✅ **Simplicity**: No complex alarm scheduling
- ✅ **Immediate feedback**: Users know their action was successful
- ✅ **Cross-platform**: Works identically on Android and iOS

### Notification Types

| Action | Title | Body |
|--------|-------|------|
| Add Task | "Task Added" | Task title |
| Complete Task | "Task Completed" | "Great job!" |
| Delete Task | "Task Deleted" | Task title |

---

## ⚙️ Configuration

### Android Setup

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
    <application>
        <!-- Notification Icon -->
        <meta-data
            android:name="com.google.firebase.messaging.default_notification_icon"
            android:resource="@drawable/ic_notification" />
    </application>
    
    <!-- Optional: For scheduled notifications in future -->
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
    <uses-permission android:name="android.permission.USE_EXACT_ALARM" />
</manifest>
```

---

## 🧪 Testing

### Tested Scenarios

- ✅ Tasks persist after app restart
- ✅ Edit task updates database immediately
- ✅ Search reflects live database data
- ✅ Notifications trigger correctly for all actions
- ✅ No UI overflow or layout issues
- ✅ Date picker works correctly
- ✅ Empty state displays when no tasks exist

### Manual Testing Checklist

```
✅ Add task without date
✅Add task with date
✅ Edit task title
✅ Edit task date
✅ Mark task as complete
✅ Delete task
✅ Search for task
✅ Restart app and verify data persistence
```


## 👤 Authors

**Nour Yaakoub**
**Eya Ben Ismail**
**Ikram Kalkoul**


---



Made with ❤️ and Flutter

</div>
