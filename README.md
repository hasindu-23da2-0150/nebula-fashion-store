# Nebula Fashion Store

CIT211 – Mobile Software Development
Student: R.M. Hasindu Chamath Dilmina
Student ID: 23DA2-0150

## Overview
A complete Flutter e-commerce mobile application for a fashion store,
integrated with Firebase for authentication, database, and storage.

## Features
- User registration and login (Firebase Auth)
- Product browsing by category (Firestore)
- Shopping cart with real-time sync (Firestore)
- Order placement and history (Firestore)
- Profile management with photo upload (Firebase Storage)
- Secure account deletion with password confirmation

## Technologies
- Flutter (Dart)
- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Provider (state management)
- Google Fonts (Poppins)

## How to Run

### Prerequisites
- Flutter SDK installed (3.x or above)
- A Firebase project configured

### Setup
1. Clone this repository:
   git clone https://github.com/YOUR-USERNAME/nebula-fashion-store.git

2. Navigate to the project folder:
   cd nebula-fashion-store/fashion_store_app

3. Install dependencies:
   flutter pub get

4. Configure Firebase:
   - Create a Firebase project at https://console.firebase.google.com
   - Enable Authentication (Email/Password)
   - Create Firestore database
   - Enable Firebase Storage
   - Run: flutterfire configure
   - This generates lib/firebase_options.dart

5. Run the app:
   flutter run -d chrome

## Project Structure

lib/
├── main.dart
├── models/
├── providers/
├── screens/
├── services/
├── widgets/
└── utils/
