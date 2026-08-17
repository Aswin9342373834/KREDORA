# 💜 KREDORA

### Secure Digital Identity & KYC Management Mobile Application

KREDORA is a Flutter-based mobile application designed to provide a secure and user-friendly platform for **digital identity, KYC verification, profile management, document storage, and identity-based services**.

The application combines **Firebase Authentication** for phone-number OTP verification with **Supabase** for backend database, storage, and application data management.

---

## 📱 Application Overview

KREDORA provides users with a centralized digital identity experience where they can:

* Register and authenticate using their mobile number
* Receive and verify SMS OTP
* Manage their personal profile
* Upload KYC/identity documents
* Store document information securely
* View their verification status
* Access wallet-related features
* Scan QR codes
* View account activity
* Manage application settings

The application is built with a modern, responsive interface focused on simplicity, security, and usability.

---

## ✨ Features

### 🔐 Phone OTP Authentication

KREDORA uses Firebase Phone Authentication for secure mobile-number verification.

**Authentication flow:**

```text
Enter Mobile Number
        ↓
Firebase Phone Authentication
        ↓
SMS OTP
        ↓
Enter OTP
        ↓
OTP Verification
        ↓
Authenticated User
```

Features include:

* Mobile number authentication
* SMS OTP verification
* OTP verification screen
* Resend OTP functionality
* OTP countdown timer
* Firebase authentication state
* Session persistence
* Authentication error handling

---

### 👤 User Profile

Users can manage their personal information from the profile section.

Profile information includes:

* Full Name
* Email
* Phone Number
* Date of Birth
* Gender
* Address
* Profile status

Users can edit their information through the **Edit Profile** screen.

---

### 📄 KYC Document Management

The application supports document upload for KYC and identity verification.

Users can:

* Select documents from the device
* Upload documents to Supabase Storage
* Store document metadata
* View uploaded documents
* Maintain documents associated with their account

The document architecture follows:

```text
Select Document
      ↓
Validate File
      ↓
Supabase Storage
      ↓
Upload Successful
      ↓
Store Document Path / Metadata
      ↓
Display Document
```

Sensitive documents should be stored using a private Supabase Storage bucket with appropriate access policies.

---

### 🗄️ Supabase Backend

Supabase is used as the backend platform for application data.

KREDORA uses Supabase for:

* PostgreSQL database
* User profile data
* KYC/document metadata
* Storage
* Backend API
* Row Level Security
* Realtime/backend functionality where required

Architecture:

```text
                    KREDORA
                       │
              ┌────────┴────────┐
              │                 │
              ▼                 ▼
       Firebase Auth        Supabase
       Phone OTP            Backend
              │                 │
              ▼        ┌────────┴────────┐
          SMS OTP      │                 │
                       ▼                 ▼
                  PostgreSQL         Storage
                   Database          Documents
```

---

## 📲 Main Application Screens

### Splash Screen

The application starts with a branded splash screen before navigating to the authentication flow.

---

### Login Screen

The login screen allows users to authenticate using their mobile number.

```text
KREDORA
   ↓
Mobile Number
   ↓
Send OTP
```

---

### OTP Verification Screen

Users enter the OTP received on their registered mobile number.

Features:

* 6-digit OTP input
* Verify button
* Resend OTP
* Countdown timer
* Error handling
* Loading state

---

### Home

The home section provides access to the main application functionality.

---

### Wallet

The wallet section provides the interface for wallet-related functionality.

---

### QR Scanner

KREDORA includes a QR scanning interface for identity or application-specific QR operations.

---

### Activity

Users can view relevant account/application activity.

---

### Profile

The profile section displays:

* User avatar/initials
* User name
* Verification status
* Personal information
* Account details
* Profile management

---

## 🎨 UI/UX

KREDORA uses a modern purple-based visual design.

### Design Characteristics

* Purple gradient theme
* Rounded cards
* Responsive layouts
* Modern typography
* Clear navigation
* Bottom navigation bar
* Consistent icons
* Mobile-first design
* User-friendly forms
* Loading and error states

Example navigation:

```text
┌─────────────────────────────────────────┐
│               KREDORA                   │
│                                         │
│             Application                 │
│                                         │
├─────────────────────────────────────────┤
│ Home │ Wallet │ Scan │ Activity │ Profile│
└─────────────────────────────────────────┘
```

---

# 🏗️ Technology Stack

| Technology              | Purpose                        |
| ----------------------- | ------------------------------ |
| Flutter                 | Mobile application development |
| Dart                    | Programming language           |
| Firebase Authentication | Phone OTP authentication       |
| Firebase Core           | Firebase initialization        |
| Supabase                | Backend platform               |
| PostgreSQL              | Application database           |
| Supabase Storage        | Document storage               |
| REST API                | Backend communication          |
| Git                     | Version control                |
| GitHub                  | Source code hosting            |
| Android Studio          | Development environment        |

---

# 📦 Important Flutter Packages

The project uses Flutter packages according to the implemented features.

Important packages include:

```yaml
firebase_core
firebase_auth
supabase_flutter
```

Additional packages may be used for:

* QR scanning
* File selection
* Document handling
* UI components
* Notifications
* Device functionality

Check `pubspec.yaml` for the complete and current dependency list.

---

# 📁 Project Structure

The project follows a modular Flutter structure.

```text
KREDORA/
│
├── android/
│   └── Android application configuration
│
├── ios/
│   └── iOS application configuration
│
├── lib/
│   │
│   ├── main.dart
│   │
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── login_screen.dart
│   │   ├── otp_screen.dart
│   │   ├── profile_screen.dart
│   │   ├── settings_screen.dart
│   │   └── backend_test_screen.dart
│   │
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── identity_service.dart
│   │   ├── kyc_service.dart
│   │   ├── profile_service.dart
│   │   ├── notification_service.dart
│   │   ├── activity_service.dart
│   │   ├── supabase_service.dart
│   │   └── env_config.dart
│   │
│   └── firebase_options.dart
│
├── supabase/
│   └── migrations/
│       └── 001_kredora_schema.sql
│
├── test/
│   ├── widget_test.dart
│   └── supabase_backend_test.dart
│
├── pubspec.yaml
├── pubspec.lock
├── supabase_schema.sql
└── README.md
```

---

# 🔐 Authentication Architecture

KREDORA uses Firebase Phone Authentication.

```text
                   User
                    │
                    ▼
             Mobile Number
                    │
                    ▼
             Firebase Auth
                    │
                    ▼
                SMS OTP
                    │
                    ▼
              OTP entered
                    │
                    ▼
            OTP verification
                    │
                    ▼
          Firebase Auth User
                    │
                    ▼
             KREDORA App
```

Firebase is responsible for authentication while Supabase is responsible for application backend functionality.

---

# 🗄️ Backend Architecture

The backend consists of:

```text
Flutter Application
        │
        ├───────────────┐
        │               │
        ▼               ▼
 Firebase Auth      Supabase
        │               │
        │        ┌──────┴──────┐
        │        │             │
        │        ▼             ▼
        │   PostgreSQL      Storage
        │    Database       Documents
        │
        ▼
      SMS OTP
```

---

# 🛡️ Security

Security is an important part of KREDORA.

The application should follow these practices:

### Authentication

* Firebase Phone Authentication
* OTP verification
* Authentication state management
* Session handling

### Database

* Supabase Row Level Security
* User-specific database access
* Restricted database operations

### Storage

* Private storage for sensitive KYC documents
* User-specific storage paths
* Storage access policies
* Signed URLs where required

### Secrets

Never commit sensitive credentials such as:

```text
Supabase service_role key
Twilio Auth Token
Private API keys
Firebase private service-account credentials
Client secrets
```

The Flutter application should only use credentials intended for client-side use.

---

# ⚙️ Installation & Setup

## 1. Clone the Repository

```bash
git clone https://github.com/Aswin9342373834/KREDORA.git
```

Navigate into the project:

```bash
cd KREDORA
```

---

## 2. Install Flutter Dependencies

Run:

```bash
flutter pub get
```

---

## 3. Check Flutter Installation

Run:

```bash
flutter doctor
```

Resolve any required Flutter/Android configuration issues.

---

# 🔥 Firebase Configuration

The project uses Firebase Phone Authentication.

### Step 1

Open the Firebase Console.

Create/select the Firebase project associated with KREDORA.

### Step 2

Enable:

```text
Firebase Console
      ↓
Authentication
      ↓
Sign-in method
      ↓
Phone
      ↓
Enable
```

### Step 3

Configure the Android application in Firebase.

Make sure the Android package name matches the Flutter project.

### Step 4

Add Android SHA fingerprints.

Generate them using:

```bash
cd android
```

Windows:

```bash
.\gradlew signingReport
```

Add the required:

```text
SHA-1
SHA-256
```

fingerprints to Firebase Project Settings.

### Step 5

Ensure Firebase configuration files are correctly generated/configured for the project.

---

# 📱 Firebase Test Numbers

During development, Firebase provides a way to configure fictional test phone numbers and verification codes.

This is useful for testing without repeatedly sending real SMS messages.

Test numbers should only be used for development/testing.

For production, use real Firebase Phone Authentication configuration.

---

# 🟢 Supabase Configuration

Create/select the Supabase project used by KREDORA.

The application requires:

```text
Supabase Project URL
Supabase Publishable/Anon Key
```

Do not use the Supabase service-role key inside the Flutter application.

---

## Database

The repository contains Supabase schema/migration files.

Relevant files include:

```text
supabase/migrations/001_kredora_schema.sql
supabase_schema.sql
```

Run the appropriate schema through the Supabase SQL Editor if the database has not already been configured.

---

# 📂 Supabase Storage

Create/configure the Storage bucket required by the application's document upload implementation.

For KYC or identity documents, use a **private bucket** whenever appropriate.

Configure Storage policies so authenticated users can access only the documents they are authorized to access.

---

# ▶️ Running the Application

Connect an Android device or start an Android emulator.

Check available devices:

```bash
flutter devices
```

Run the application:

```bash
flutter run
```

For a specific device:

```bash
flutter run -d <device-id>
```

---

# 🧪 Testing

Run static analysis:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

Run the complete application:

```bash
flutter run
```

---

# 🔄 Git Workflow

To update the repository after making changes:

```bash
git status
```

Add changes:

```bash
git add .
```

Commit:

```bash
git commit -m "Update KREDORA application"
```

Push:

```bash
git push origin main
```

---

# 🚀 Deployment

The project is primarily designed as a Flutter mobile application.

A release Android build can be generated using:

```bash
flutter build apk --release
```

The APK will be generated under:

```text
build/app/outputs/flutter-apk/
```

For an Android App Bundle:

```bash
flutter build appbundle --release
```

---

# 🧩 Application Flow

The overall KREDORA flow is:

```text
                    START
                      │
                      ▼
                 Splash Screen
                      │
                      ▼
                  Login Screen
                      │
                      ▼
              Enter Phone Number
                      │
                      ▼
             Firebase SMS OTP
                      │
                      ▼
                Verify OTP
                      │
                ┌─────┴─────┐
                │           │
              Failed      Success
                │           │
                ▼           ▼
             Retry        Home
                            │
              ┌─────────────┼─────────────┐
              │             │             │
              ▼             ▼             ▼
           Wallet         Scan         Activity
                            │
                            ▼
                         Profile
                            │
                    ┌───────┴────────┐
                    │                │
                    ▼                ▼
              Edit Profile      KYC Documents
                    │                │
                    ▼                ▼
                Supabase         Supabase
                Database          Storage
```

---

# 📊 KYC Document Flow

```text
User
 │
 ▼
Select Document
 │
 ▼
File Validation
 │
 ▼
Supabase Storage
 │
 ▼
Upload Document
 │
 ▼
Get Storage Path
 │
 ▼
Save Document Metadata
 │
 ▼
Supabase Database
 │
 ▼
Document Available in Profile
```

---

# 🎯 Project Objectives

The main objectives of KREDORA are:

1. Provide secure mobile authentication.
2. Simplify digital identity management.
3. Provide a centralized user profile.
4. Support KYC document management.
5. Securely store application data.
6. Provide a modern mobile user experience.
7. Integrate cloud-based backend services.
8. Reduce repetitive identity-related data entry.
9. Provide a scalable architecture for future digital identity features.

---

# 🔮 Future Enhancements

Potential future improvements include:

* AI-powered document verification
* OCR-based document data extraction
* Face verification
* Liveness detection
* Digital identity QR generation
* Digital identity sharing
* Advanced KYC status tracking
* Blockchain-based identity verification
* Multi-factor authentication
* Biometric authentication
* Push notifications
* Advanced wallet functionality
* Admin dashboard
* Verification officer dashboard
* Audit logs
* Advanced fraud detection
* Multi-language support

---

# 🧑‍💻 Development

KREDORA is developed using:

```text
Flutter
Dart
Firebase
Supabase
PostgreSQL
Android Studio
Git
GitHub
```

The project follows a service-based architecture to separate:

* Authentication
* Profile management
* KYC
* Notifications
* Activity
* Supabase communication
* Identity services

This makes the application easier to maintain and extend.

---

# 🐛 Troubleshooting

## Firebase OTP not received

Check:

* Firebase Phone Authentication is enabled.
* Phone number is in international format.
* Android package name is correct.
* SHA-1 is configured.
* SHA-256 is configured.
* Firebase configuration is correct.
* SMS region settings allow the required country.
* Device has an active internet connection.

---

## Supabase profile update fails

Check:

* Required database table exists.
* Column names match the Flutter code.
* Supabase Data API access is configured.
* RLS policies are correct.
* User identifier is correct.
* Supabase project URL is correct.
* Publishable/anon key is correct.

---

## Document upload fails

Check:

* Storage bucket exists.
* Bucket name matches the Flutter code.
* Storage policies allow the required operation.
* User authentication is valid.
* File size/type is supported.
* Database document metadata table exists.
* Storage path is generated correctly.

---

# 📌 Important Security Notice

Never commit the following to GitHub:

```text
.env files containing secrets
Supabase service_role key
Twilio Auth Token
Twilio Client Secret
Firebase service-account private keys
Private API credentials
Database passwords
```

If a secret is accidentally committed, revoke/rotate it immediately.

---

# 📜 License

This project is currently intended for **educational, academic, and project-development purposes**.

If this project is later released publicly, add an appropriate open-source license such as MIT, Apache 2.0, or another license that matches the project's requirements.

---

# 👨‍💻 Project

**Project Name:** KREDORA

**Platform:** Android / Flutter

**Authentication:** Firebase Phone Authentication

**Backend:** Supabase

**Database:** PostgreSQL

**Storage:** Supabase Storage

**Development Environment:** Android Studio

**Version Control:** Git & GitHub

---

# ⭐ Support

If you find this project useful, consider giving the repository a ⭐ on GitHub.

---

## KREDORA

### Secure. Simple. Digital.

```text
┌─────────────────────────────────────────────┐
│                                             │
│                  KREDORA                    │
│                                             │
│       Digital Identity & KYC Platform       │
│                                             │
│     Firebase  •  Supabase  •  Flutter       │
│                                             │
└─────────────────────────────────────────────┘
```
