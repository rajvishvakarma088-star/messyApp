# GharKa Mess Management System

GharKa is a complete mess management mobile application built with Flutter, Riverpod, GoRouter, and Firebase (Auth, Firestore, Storage, Cloud Messaging) designed for Indian paying-guest (PG) and hostel messes.

## Tech Stack
*   **Framework:** Flutter 3.x
*   **State Management:** Riverpod (`flutter_riverpod`, `hooks_riverpod`)
*   **Backend:** Firebase (Auth, Firestore Database, Storage, Cloud Messaging)
*   **Local Storage:** `shared_preferences`, `flutter_secure_storage`
*   **Navigation:** `go_router`
*   **Payments & Share:** `url_launcher` (UPI intent deep-links), `share_plus` (WhatsApp invoices)
*   **UI Assets & Extras:** `google_fonts` (Plus Jakarta Sans), `shimmer`, `fl_chart`, `lottie`, `gap`

---

## Getting Started

### 1. Firebase Project Setup
1.  Go to the [Firebase Console](https://console.firebase.google.com/) and create a new project named `GharKa Mess`.
2.  Enable **Phone Authentication** and **Email/Password Provider** in Firebase Auth settings.
3.  Create a **Firestore Database** in production mode.
4.  Create a **Storage Bucket** (default options are fine).
5.  Install the Firebase CLI on your computer:
    ```bash
    npm install -g firebase-tools
    firebase login
    ```
6.  Install the FlutterFire CLI:
    ```bash
    dart pub global activate flutterfire_cli
    ```
7.  Run the configuration helper from the project root:
    ```bash
    flutterfire configure
    ```
    This will register your iOS/Android/Web apps and overwrite/update `lib/firebase_options.dart` automatically.

### 2. Deploy security rules & indexes
1.  Initialize Firebase in the project root:
    ```bash
    firebase init firestore
    ```
    (Select `firestore.rules` and `firestore.indexes.json` when asked to link configuration files).
2.  Deploy the configurations to your live project:
    ```bash
    firebase deploy --only firestore
    ```

### 3. Run the App Locally
1.  Download dependencies:
    ```bash
    flutter pub get
    ```
2.  Run the static analysis check to ensure there are no compilation errors:
    ```bash
    flutter analyze
    ```
3.  Launch the emulator or link your physical device and run:
    ```bash
    flutter run
    ```

---

## Key Features
*   **Double Roles:** Owners manage schedules, mark check-ins, add members, and generate bills. Members rate meals, apply for leaves, and pay bills.
*   **Live Bill Recalculator:** A pure calculator calculates monthly bills dynamically as check-in states or leave records change (no manual generation needed for members).
*   **UPI Pay Intents:** Launches payment apps immediately (GPay, PhonePe, BHIM) with correct deep-link parameters.
*   **WhatsApp Share:** Generates text invoices containing markdown summaries to send directly to residents.
