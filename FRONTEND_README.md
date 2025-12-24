# Smart Hospital - Flutter Frontend Application

## 📱 Overview

This is the Flutter mobile/web application for the Smart Hospital system. It provides a user-friendly interface for patient data entry, preliminary diagnosis, and medical document management.

**Technology:** Flutter 3.x | Dart | Firebase | Material Design 3

---

## 🏗️ Project Structure

```
hospital/
├── lib/
│   ├── main.dart                           # App entry point
│   ├── firebase_options.dart              # Firebase configuration
│   ├── models/
│   │   └── medical_record.dart            # Data models
│   ├── services/
│   │   ├── auth_service.dart              # Firebase authentication
│   │   ├── ml_api_service.dart            # ML backend API calls
│   │   └── firestore_service.dart         # Firestore database operations
│   └── screens/
│       ├── auth_screen.dart               # Login/Sign up
│       ├── home_screen.dart               # Dashboard
│       ├── clinical_data_screen.dart      # Form for patient data
│       ├── medical_documents_screen.dart  # Document management
│       └── medical_history_screen.dart    # View past records
├── pubspec.yaml                            # Dependencies
├── pubspec.lock                            # Locked dependencies
└── README.md                               # This file
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter 3.x SDK
- Dart 3.x
- Android SDK / iOS SDK (depending on target platform)
- Firebase Account
- ML Backend running on http://localhost:5000

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Configure Firebase

Edit `lib/firebase_options.dart` with your Firebase credentials:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'YOUR_API_KEY',
  appId: 'YOUR_APP_ID',
  messagingSenderId: 'YOUR_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
  authDomain: 'YOUR_AUTH_DOMAIN',
  storageBucket: 'YOUR_BUCKET',
  measurementId: 'YOUR_MEASUREMENT_ID',
);
```

### 3. Configure ML Backend URL

Edit `lib/services/ml_api_service.dart`:

```dart
static const String baseUrl = 'http://localhost:5000';
```

For production, use your deployed backend URL.

### 4. Run the Application

**Development (Web):**
```bash
flutter run -d chrome
```

**Android:**
```bash
flutter run -d android
```

**iOS:**
```bash
flutter run -d ios
```

**Desktop:**
```bash
flutter run -d windows  # or macos, linux
```

---

## 📚 Application Architecture

### Model-View-Service Pattern

```
┌─────────────────────────────────────┐
│         Flutter UI (Screens)        │
├─────────────────────────────────────┤
│  - AuthScreen                       │
│  - HomeScreen                       │
│  - ClinicalDataScreen              │
│  - MedicalDocumentsScreen          │
│  - MedicalHistoryScreen            │
└─────────────────────────────────────┘
           │    │    │    │    │
           ▼    ▼    ▼    ▼    ▼
┌─────────────────────────────────────┐
│         Service Layer               │
├─────────────────────────────────────┤
│  - AuthService (Firebase Auth)      │
│  - MLApiService (ML Backend)        │
│  - FirestoreService (Database)      │
└─────────────────────────────────────┘
           │         │         │
           ▼         ▼         ▼
┌──────────────┐ ┌────────────┐ ┌─────────┐
│  Firebase    │ │   Python   │ │Firestore│
│   Auth       │ │   ML API   │ │Database │
└──────────────┘ └────────────┘ └─────────┘
```

### Data Models

**ClinicalData:** Represents patient clinical values
```dart
class ClinicalData {
  final int age;
  final int gender;
  final double temperature;
  final int bloodPressureSystolic;
  final int bloodPressureDiastolic;
  final int heartRate;
  final int glucose;
  final double hemoglobin;
  final double whiteBloodCells;
  final int platelets;
}
```

**DiagnosisResult:** Result from ML prediction
```dart
class DiagnosisResult {
  final String diagnosis;      // Normal, Hypertension, Diabetes
  final double confidence;     // 0-100
  final String note;          // Important medical note
  final DateTime timestamp;   // When prediction was made
}
```

**MedicalDocument:** Medical file metadata
```dart
class MedicalDocument {
  final String id;
  final String fileName;
  final String type;           // PDF, Image, Document
  final String storageUrl;     // Firebase Storage URL
  final DateTime uploadedAt;
  final String uploadedBy;     // User ID
}
```

---

## 🔐 Authentication Flow

### Sign Up Flow

```
User Input Email/Password
         │
         ▼
AuthService.signUp()
         │
         ▼
Firebase Auth Create User
         │
         ▼
User Logged In → HomeScreen
```

### Sign In Flow

```
User Input Email/Password
         │
         ▼
AuthService.signIn()
         │
         ▼
Firebase Auth Sign In
         │
         ▼
User Logged In → HomeScreen
```

### Logout Flow

```
User Clicks Logout
         │
         ▼
AuthService.signOut()
         │
         ▼
Firebase Auth Sign Out
         │
         ▼
User Logged Out → AuthScreen
```

---

## 📋 Screen Descriptions

### 1. AuthScreen
- User registration and login
- Email/password validation
- Error messaging
- Toggle between Sign Up and Sign In modes

**Key Features:**
- ✅ Email validation
- ✅ Password strength requirements
- ✅ Error display
- ✅ Loading states

### 2. HomeScreen (Dashboard)
- Welcome message with user email
- Quick access cards to all features
- System status information
- Backend health indicator

**Quick Access Cards:**
1. **Clinical Data** - Enter patient vital signs
2. **Medical Documents** - Upload and manage files
3. **Medical History** - View past diagnoses
4. **Profile** - User settings (coming soon)

### 3. ClinicalDataScreen
- Form to enter patient clinical data
- Organized into sections:
  - Patient Demographics (age, gender)
  - Vital Signs (temperature, BP, heart rate)
  - Laboratory Values (glucose, hemoglobin, etc.)
- Submit button triggers ML API call
- Displays preliminary diagnosis result
- Saves data to Firestore

**Data Entry:**
```
Demographics:
├── Age (18-120)
└── Gender (Male/Female)

Vital Signs:
├── Temperature (°C)
├── Blood Pressure (Systolic/Diastolic)
└── Heart Rate (bpm)

Laboratory Values:
├── Glucose (mg/dL)
├── Hemoglobin (g/dL)
├── White Blood Cells (K/uL)
└── Platelets (K/uL)
```

### 4. MedicalDocumentsScreen
- Upload medical documents (PDF, images, documents)
- List of uploaded documents
- Delete documents
- Document metadata display

**Supported File Types:**
- 📄 PDF (.pdf)
- 🖼️ Images (.jpg, .jpeg, .png)
- 📋 Documents (.doc, .docx)

### 5. MedicalHistoryScreen
- View all past diagnoses
- Organized chronologically (newest first)
- Expandable cards showing:
  - Diagnosis name and confidence
  - Input clinical data
  - Medical note
  - Timestamp

---

## 🔌 API Integration

### ML Backend Integration

**File:** `lib/services/ml_api_service.dart`

#### Health Check
```dart
Future<bool> checkBackendHealth() async {
  // GET /health
}
```

#### Get Prediction
```dart
Future<DiagnosisResult> getPreliminaryDiagnosis(ClinicalData data) async {
  // POST /predict with clinical data
  // Returns DiagnosisResult
}
```

#### Get Backend Info
```dart
Future<Map<String, dynamic>> getBackendInfo() async {
  // GET /info
}
```

### Database Integration

**File:** `lib/services/firestore_service.dart`

#### Save Medical Record
```dart
Future<void> saveMedicalRecord(
  ClinicalData clinicalData,
  DiagnosisResult diagnosisResult,
) async {
  // Saves to users/{userId}/medical_records
}
```

#### Fetch Medical Records
```dart
Future<List<DiagnosisResult>> getMedicalRecords() async {
  // Retrieves from users/{userId}/medical_records
  // Sorted by timestamp (newest first)
}
```

#### Upload Medical Document
```dart
Future<void> uploadMedicalDocument(String fileName, String filePath) async {
  // Uploads file to Firebase Storage
  // Saves metadata to Firestore
}
```

#### Fetch Documents
```dart
Future<List<MedicalDocument>> getMedicalDocuments() async {
  // Retrieves from users/{userId}/medical_documents
}
```

#### Delete Document
```dart
Future<void> deleteMedicalDocument(String documentId) async {
  // Removes from Firestore and Storage
}
```

---

## 🎨 UI Components

### Custom Widgets

#### DashboardCard
- Reusable card for quick access
- Icon, title, subtitle
- Tap to navigate

#### ClinicalTextField
- Customized text field with validation
- Currency/number formatting
- Error messages

#### DiagnosisResultCard
- Displays diagnosis with confidence
- Color-coded by diagnosis type
- Medical disclaimer

#### MedicalRecordTile
- Expandable tile for history
- Shows diagnosis badge
- Expandable details

---

## 📦 Dependencies

**Core Framework:**
- `flutter` - UI framework
- `firebase_core` - Firebase initialization
- `firebase_auth` - User authentication
- `cloud_firestore` - Real-time database
- `firebase_storage` - File storage

**State Management & HTTP:**
- `provider` - State management
- `http` - HTTP requests

**Utilities:**
- `intl` - Date/time formatting
- `file_picker` - File selection
- `image_picker` - Image selection

---

## 🧪 Testing

### Manual Testing Checklist

**Authentication:**
- [ ] Sign up with new email
- [ ] Sign in with existing email
- [ ] Invalid email format shows error
- [ ] Short password shows error
- [ ] Logout works
- [ ] Auth state persists on app restart

**Clinical Data:**
- [ ] All fields are required
- [ ] Invalid numbers show error
- [ ] Submit with valid data succeeds
- [ ] Diagnosis displays correctly
- [ ] Result saves to Firestore
- [ ] Backend unavailable message shows when needed

**Documents:**
- [ ] Upload PDF succeeds
- [ ] Upload image succeeds
- [ ] File appears in list
- [ ] Delete prompts confirmation
- [ ] Delete removes from list
- [ ] Storage uses correct path

**History:**
- [ ] Records display chronologically
- [ ] Newest records appear first
- [ ] Expand card shows details
- [ ] Timestamp shows correctly
- [ ] Empty state displays when no records

---

## 🚀 Building for Production

### Web Build

```bash
flutter build web --release
```

Deploy to:
- Firebase Hosting
- Netlify
- Vercel
- AWS S3 + CloudFront

### Android Build

```bash
# APK (for distribution)
flutter build apk --release

# App Bundle (for Google Play)
flutter build appbundle --release
```

### iOS Build

```bash
flutter build ipa --release
```

Upload to Apple App Store.

---

## 🔒 Security Best Practices

### Data Security
- ✅ No sensitive data in logs
- ✅ Encrypted data transmission
- ✅ Firestore security rules enforce user-specific access
- ✅ Storage rules restrict to authenticated users

### Firebase Security Rules

**Firestore:**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
      
      match /medical_records/{document=**} {
        allow read, write: if request.auth.uid == userId;
      }
      
      match /medical_documents/{document=**} {
        allow read, write: if request.auth.uid == userId;
      }
    }
  }
}
```

**Storage:**
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/{allPaths=**} {
      allow read, write: if request.auth.uid == userId;
    }
  }
}
```

---

## 🐛 Troubleshooting

### Build Errors

**"Flutter SDK not found"**
```bash
# Add Flutter to PATH
# Restart terminal
flutter doctor
```

**"Android SDK not found"**
```bash
# Download Android SDK
# Set ANDROID_HOME environment variable
flutter config --android-sdk-path /path/to/android/sdk
```

### Runtime Errors

**"Firebase not initialized"**
- Check `firebase_options.dart` has correct credentials
- Ensure Firebase project is active
- Run `flutter pub get` and `flutter pub upgrade`

**"ML Backend unavailable"**
- Start Flask backend: `python app.py`
- Check backend URL in `ml_api_service.dart`
- Verify firewall isn't blocking port 5000

**"Firestore permission denied"**
- Check Firestore security rules
- Ensure user is authenticated
- Verify user ID matches Firestore path

---

## 📈 Performance Optimization

### Tips for Faster App

1. **Enable Release Mode**
   ```bash
   flutter run --release
   ```

2. **Use const Constructors**
   - All widgets should use `const` where possible
   - Reduces rebuild overhead

3. **Image Optimization**
   - Compress medical document images before upload
   - Use image caching

4. **Firestore Queries**
   - Limit query results with `.limit(10)`
   - Index frequently queried fields
   - Use pagination for large datasets

---

## 📚 File Organization

### Best Practices Followed

✅ **Separation of Concerns**
- UI logic in screens
- Business logic in services
- Data models separate

✅ **Reusable Components**
- Custom widgets in separate files
- Shared styles in theme file

✅ **State Management**
- Services handle data
- Widgets rebuild on data changes
- No global state pollution

✅ **Error Handling**
- Try-catch blocks in async operations
- User-friendly error messages
- Proper exception types

---

## 🔄 Development Workflow

1. **Create Feature Branch**
   ```bash
   git checkout -b feature/new-feature
   ```

2. **Make Changes**
   - Update models if needed
   - Add/modify services
   - Create/update screens

3. **Test Locally**
   ```bash
   flutter run -d chrome
   ```

4. **Format Code**
   ```bash
   flutter format lib/
   ```

5. **Analyze Code**
   ```bash
   flutter analyze
   ```

6. **Commit & Push**
   ```bash
   git add .
   git commit -m "feat: description of changes"
   git push origin feature/new-feature
   ```

---

## 📚 Additional Resources

- [Flutter Documentation](https://flutter.dev)
- [Firebase for Flutter](https://firebase.google.com/docs/flutter/setup)
- [Material Design 3](https://m3.material.io/)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)

---

## 📄 License

Part of Smart Hospital academic project.

---

**Last Updated:** December 2025  
**Version:** 1.0.0  
**Status:** Ready for Academic Submission ✅
