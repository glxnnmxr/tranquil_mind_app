# Tranquil - Wellness App

A Flutter wellness application focused on mental health, meditation, and stress relief.

## Features

- User authentication and registration
- Guided meditation and relaxation exercises
- Mood tracking and wellness resources
- Community content sharing with image support
- Sleep tracking and healthy habits guidance

## Setup Instructions

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Firebase Setup
- Configure Firebase project
- Add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
- Enable Authentication and Firestore

### 3. Firestore Index Setup (Required for Category Filtering)
To enable category filtering, create a composite index in Firestore:

1. Go to Firebase Console → Firestore Database → Indexes
2. Click "Create Index"
3. Collection ID: `shared_content`
4. Fields to index:
   - `category` (Ascending)
   - `dateCreated` (Descending)
5. Click "Create"

This index is required for the category filtering to work properly.

### 4. Image Picker Permissions

#### Android
Add the following permissions to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
```

#### iOS
Add the following keys to `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to take photos for content sharing.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs photo library access to select images for content sharing.</string>
```

### 5. Run the App
```bash
flutter run
```

## Community Features

Users can now:
- Share wellness tips and experiences
- Add personal photos from their device
- View content from other community members
- Filter content by categories (TIPS, TECHNIQUES, GUIDE, HABITS)
- Delete their own shared content

## Category Filtering

The app now properly filters community content by category:
- **TIPS**: Mental health tips and advice
- **TECHNIQUES**: Stress relief and relaxation techniques
- **GUIDE**: Sleep and wellness guides
- **HABITS**: Healthy lifestyle habits
- **ALL**: Shows all community content

Each category shows:
1. The original curated resource for that category
2. Community-shared content specific to that category
3. A message when no community content exists yet

## Dependencies

- Flutter SDK
- Firebase (Auth, Firestore)
- Google Fonts
- Image Picker
- Provider (State Management)
- Audio Players
- And more...

## Contributing

Feel free to contribute to this wellness app by adding new features or improving existing ones.
