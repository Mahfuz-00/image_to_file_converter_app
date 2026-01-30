# Image to File Converter App

**A Flutter-based image conversion and document management application.**

This project is a take-home Flutter coding assignment that implements a complete File History & Favorites feature using the simplest_document_scanner package. The app allows users to scan images (via live camera or gallery), convert them into files (currently focusing on PDFs), persist them locally, manage a searchable history, mark documents as favorites, and safely handle deletion and file inconsistencies. In the future, support for more file types can be added.

The implementation follows Clean Architecture principles with a clear separation between Presentation, Domain, and Data layers, and uses BLoC for predictable state management.

---

## Table of Contents

* [Features](#features)
* [Screenshots](#screenshots)
* [Project Structure](#project-structure)
* [Getting Started](#getting-started)
* [Implementation Questions & Answers](#implementation-questions--answers)

---

## Features

* **Document Scanning**

    * Scan images using camera or gallery
    * Generate PDF outputs (future support for more file types)

* **Document History**

    * View all scanned and saved files
    * Display file name, size, type, and created date

* **Favorites**

    * Mark/unmark files as favorites
    * Instant UI update using optimistic state updates

* **Search**

    * Search files by name using a dedicated search delegate

* **Sorting**

    * Sort files by time, name, size, or type

* **Delete**

    * Swipe-to-delete files from history

* **Robust File Handling**

    * Automatically removes files that no longer exist on disk

---

## Screenshots

Screenshots are located in the `/Screenshots` directory.

### Landing Page

<table>
  <tr>
    <td><img src="Screenshots/Landing%20Page.jpeg" width="300"/></td>
    <td><img src="Screenshots/Landing%20Page%202.jpeg" width="300"/></td>
  </tr>
</table>

### Scan Document

<img src="Screenshots/Scan.jpeg" width="300"/>

### Preview

<img src="Screenshots/Preview.jpeg" width="300"/>

### Details

<img src="Screenshots/Details.jpeg" width="300"/>

### Search Result

<img src="Screenshots/Search Result.jpeg" width="300"/>

---

## Project Structure

```
lib/
|--- common/
|    |--- widgets/
|         |--- document_card.dart          // Shared UI logic (List & Search)
|--- core/
|    |--- di/
|    |    |--- injection_container.dart   // Dependency injection setup
|    |--- error/
|    |    |--- failures.dart              // Centralized error handling
|    |--- utils/
|         |--- constants.dart
|         |--- file_utils.dart
|         |--- sort_type.dart             // Shared sort enum (Bloc & UI)
|--- features/
|    |--- document_history/
|         |--- data/                      // Data Layer
|         |    |--- models/
|         |    |    |--- document_model.dart
|         |    |--- repositories/
|         |    |    |--- document_repository_impl.dart
|         |    |--- sources/
|         |         |--- document_local_datasource.dart
|         |--- domain/                    // Business Logic Layer
|         |    |--- entities/
|         |    |    |--- document.dart
|         |    |--- repositories/
|         |    |    |--- document_repository.dart
|         |    |--- usecases/
|         |         |--- delete_document.dart
|         |         |--- get_documents.dart
|         |         |--- save_document.dart
|         |         |--- search_documents.dart
|         |         |--- toggle_favorite.dart
|         |--- presentation/              // UI Layer
|              |--- bloc/
|              |    |--- document_bloc.dart
|              |    |--- document_event.dart
|              |    |--- document_state.dart
|              |--- screens/
|              |    |--- history_page.dart
|              |--- widgets/
|                   |--- document_list_view.dart
|                   |--- document_search_delegate.dart
|                   |--- empty_document_state_widget.dart
|                   |--- scan_button.dart
|--- main.dart
```

---

## Getting Started

### Prerequisites

* Flutter SDK >= 3.38.5
* Dart >= 3.10
* Android Studio or VS Code
* Android Emulator or physical device

### Installation

1. Clone the repository:

```bash
git clone <repository-url>
cd pdf_document_history
```

2. Install dependencies:

```bash
flutter pub get
```

3. Run the app:

```bash
flutter run
```

---

## Implementation Questions & Answers

### 1. How do you handle files that no longer exist on disk?

**Files involved:**

* `document_bloc.dart`
* `document_list_view.dart`

**Approach:**

* During load, each stored document is checked using `File.existsSync()`.
* Missing files are automatically removed from local storage.
* UI additionally filters out invalid files to prevent crashes.

This guarantees the history list always reflects actual files on disk.

---

### 2. How do you prevent duplicate entries in history?

**File involved:**

* `document_bloc.dart`

**Approach:**

* Before saving a document, the Bloc checks whether a document with the same file path already exists.
* If found, the save operation is skipped.

This avoids duplicate history entries even if the same file is scanned multiple times.

---

### 3. How do you optimize loading for large numbers of files?

**Files involved:**

* `document_list_view.dart`
* `document_bloc.dart`

**Optimizations:**

* `ListView.builder` is used for lazy widget creation.
* A master in-memory list (`_allDocuments`) acts as a single source of truth.
* Sorting and filtering are done in-memory instead of repeated disk reads.
* Only affected UI elements rebuild when state changes.

---

### 4. How do you handle file type detection?

**File involved:**

* `document_list_view.dart`

**Approach:**

* MIME type detection using the `mime` package.
* Fallback to file extension when MIME lookup fails.

This ensures accurate and safe file type identification.

---

### 5. What happens if storage operations fail?

**Files involved:**

* `scan_button.dart`
* `document_bloc.dart`

**Handling Strategy:**

* All file operations are wrapped in `try-catch` blocks.
* Errors are surfaced to users via SnackBars.
* Favorite toggling uses optimistic UI updates to keep the app responsive.
* Optional rollback logic can be added if persistence fails.

This ensures stability and graceful failure handling.

---

## Notes

* The project prioritizes correctness, clarity, and maintainability.
* Clean Architecture ensures scalability and testability.
* The solution focuses on core functionality as requested in the assignment.
