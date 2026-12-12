# Taskly – Your Student Life, Organized.

Taskly is an offline student planner mobile application developed using Flutter and Dart. It helps senior high school and college students organize their academic responsibilities, track tasks, manage schedules, and keep important notes in one convenient application.

## About the Project

Students often struggle to keep track of assignments, deadlines, schedules, and personal academic information. Taskly aims to provide a simple and organized solution by bringing essential student planning tools together in one mobile application.

**Target Users:** Senior high school and college/university students.

**Platform:** Android

**Technology:** Flutter and Dart

**Internet Requirement:** Not required for core app features.

## Features

- **Home Dashboard** – Displays an overview of tasks, productivity, and upcoming activities.
- **Task Management** – Add, view, edit, complete, and delete academic tasks.
- **Calendar** – View scheduled tasks based on selected dates.
- **Notes** – Create, edit, and delete personal notes.
- **Student Profile** – Manage personal and academic information.
- **Progress Tracking** – Monitor completed, pending, and overdue tasks.
- **Search and Filtering** – Find tasks and organize them by status.
- **Offline Access** – Use the app without requiring an internet connection.

## Screens

## Screenshots

### Home Dashboard
![Home](lib/sceenshots/home.png)

### Tasks
![Tasks](lib/sceenshots/Tasks.png)

### Add Task
![Add Task](lib/sceenshots/add%20task.png)

### Add Task 1
![Add Task 1](lib/sceenshots/add%20task1.png)

### Task Details
![Task Details](lib/sceenshots/task%20details.png)

### Calendar
![Calendar](lib/sceenshots/calendar.png)

### Choose Date
![Choose Date](lib/sceenshots/choose%20date.png)

### Notes
![Notes](lib/sceenshots/notes.png)

### Add Notes
![Add Notes](lib/sceenshots/add%20notes.png)

### Student Profile
![Profile](lib/sceenshots/profile.png)

### Progress Tracking
![Progress](lib/sceenshots/progress.png)

## Installation and Setup

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android emulator or Android device

### How to Run

1. Clone this repository:

   ```bash
   git clone https://github.com/424004039-ctrl/pc16-ubias-taskly.git
   ```

2. Open the project folder:

   ```bash
   cd pc16-ubias-taskly
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Run the application:

   ```bash
   flutter run
   ```

### Build APK

To generate a release APK, run:

```bash
flutter build apk --release
```

The generated APK can be found at:

`build/app/outputs/flutter-apk/app-release.apk`

## Project Structure

```text
taskly/
├── android/
├── assets/
├── ios/
├── lib/
│   └── main.dart
├── test/
├── web/
├── pubspec.yaml
└── README.md
```

## Known Limitations

- The application is designed primarily for offline use.
- Data persistence should be verified separately; data may reset when the application is restarted if local storage has not been implemented.
- The application is currently intended for Android devices.

## Technologies Used

- Flutter
- Dart
- Material Design
- Visual Studio Code
- Android Studio Emulator
- Git and GitHub

## Credits

Developed as an individual academic project for the PC16 Flutter Application Development course.

**Developer:** Breldan Dave Ubias

**Project Name:** Taskly

**Tagline:** Your Student Life, Organized.

## Repository

[Taskly – GitHub Repository](https://github.com/424004039-ctrl/pc16-ubias-taskly)
