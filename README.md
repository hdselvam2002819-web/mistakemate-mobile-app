# MistakeMate – Smart Learning Error Tracker

## Project Overview

MistakeMate is a mobile learning application designed to help
students record, review and recover from their learning mistakes.

The application provides rule-based revision recommendations
and learning progress analysis based on recorded mistakes,
difficulty levels, confidence levels and recovery status.

The application supports both online and offline operations
through Firebase Cloud Firestore.

## Academic Information

- Module: CI6330 Mobile Application Development
- Assessment: Coursework 2
- Student: Hashini Dewmini
- Student ID: K2635716
- Institution: Kingston University

## Main Features

- User registration and authentication
- Password recovery
- Personal learning dashboard
- Create, view, update and delete mistake records
- Search and filter mistake records
- Learning recovery status management
- Rule-based smart revision recommendations
- Learning progress and category analysis
- Offline data access and CRUD operations
- Automatic data synchronisation
- User-specific data storage and access control

## Technologies Used

- Flutter
- Dart
- Android Studio
- Firebase Authentication
- Cloud Firestore
- Provider
- Git and GitHub

## Application Architecture

The application follows Clean Architecture with three main
layers:

### Presentation Layer

Contains application screens, reusable widgets and Provider
state management.

### Domain Layer

Contains business entities, repository interfaces, validation
rules and application use cases.

The domain layer is independent of Firebase and the
application interface.

### Data Layer

Contains Firebase data sources, data models and repository
implementations.

## Project Structure

```text
lib/
  core/
  data/
    datasources/
    models/
    repositories/
  domain/
    entities/
    repositories/
    usecases/
  presentation/
    providers/
    screens/
    widgets/
  main.dart

test/
  domain_algorithms_test.dart
  widget_test.dart
```

## Smart Revision Algorithm

The application calculates a revision score using the
difficulty and confidence levels of each unresolved or
practicing mistake.

Mistake Score = 1 + Difficulty + (4 - Confidence)

Mistakes are grouped by subject and topic. The individual
scores are combined to determine the topic revision priority.

Priority levels:

- High: Score of 15 or above
- Medium: Score from 8 to 14
- Low: Score below 8

Mastered mistakes are excluded from revision recommendations.

## Offline Functionality

Cloud Firestore provides persistent local caching and
automatic synchronisation.

Previously synchronised records can be accessed offline.
Users can also create, update and delete records without
an active internet connection.

Pending changes are automatically synchronised when
connectivity is restored.

Conflicting changes are handled through Firestore's
built-in last-write-wins behaviour.

## Backend Integration

Firebase Authentication provides email and password
authentication.

Cloud Firestore provides backend data storage and CRUD
operations through the Firebase SDK.

Mistake records are stored using the following structure:

```text
users/{userId}/mistakes/{mistakeId}
```

Firestore security rules restrict access to authenticated
users who own the corresponding records.

## Installation and Setup

### Prerequisites

- Flutter SDK
- Android Studio
- Android SDK
- Compatible Java Development Kit
- Firebase project

### Firebase Configuration

1. Create a Firebase project.
2. Register an Android application using the package name
   com.mistakemate.mistakemate.
3. Enable Email/Password authentication.
4. Create a Cloud Firestore database.
5. Download google-services.json.
6. Place the file inside android/app/.
7. Configure the Firestore security rules shown below.

### Firestore Security Rules

```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/mistakes/{mistakeId} {
      allow read, create, update, delete:
        if request.auth != null
        && request.auth.uid == userId;
    }
  }
}
```

### Running the Application

```bash
flutter pub get
flutter devices
flutter run
```

## Testing

The application was evaluated through manual functional
testing, automated testing, security rules simulations,
offline testing and release acceptance testing.

Testing results:

| Testing Type | Result |
|---|---|
| Manual development testing | 103/103 passed |
| Smart Revision unit testing | 7/7 passed |
| Learning Progress unit testing | 5/5 passed |
| Authentication widget testing | 1/1 passed |
| Security rules simulations | 4/4 passed |
| Release acceptance testing | 12/12 passed |
| Static code analysis | No issues found |

Run automated tests:

```bash
flutter test
```

Run static code analysis:

```bash
flutter analyze
```

## Release APK

A signed Android release APK was generated and tested
on a Samsung Galaxy A24 physical device.

The APK is provided separately through the coursework
submission.

## Security and Configuration

Firebase configuration and private release signing
credentials are excluded from the public repository.

Developers must provide their own Firebase configuration
to run the application from source.

Generating a signed release APK requires a private signing
keystore and a locally configured android/key.properties file.

## Author

Hashini Dewmini

Developed for CI6330 Mobile Application Development
Coursework 2, Kingston University, 2026.