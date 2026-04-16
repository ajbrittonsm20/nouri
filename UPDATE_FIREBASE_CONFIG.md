# Update Firebase Configuration - New Project

## You Changed Project: nouri-2a44a → nouritreeets

You need to update Firebase configuration files for the new project.

---

## ✅ Method 1: Using FlutterFire CLI (Recommended)

This automatically updates all Firebase config files.

### Step 1: Install FlutterFire CLI (if not installed)
```bash
dart pub global activate flutterfire_cli
```

### Step 2: Configure Firebase
```bash
cd nouri_app
flutterfire configure
```

### Step 3: Select Your Project
1. CLI will show list of Firebase projects
2. Select: **nouritreeets** (or your new project name)
3. Select platforms: Android, iOS, Web (if needed)
4. CLI will automatically:
   - Update `firebase_options.dart`
   - Update `google-services.json` (Android)
   - Update `GoogleService-Info.plist` (iOS)

---

## ✅ Method 2: Manual Update

If you prefer to update manually:

### Step 1: Get New Configuration from Firebase Console

1. Go to: https://console.firebase.google.com
2. Select project: **nouritreeets**
3. Click **Project Settings** (gear icon)
4. Scroll to **"Your apps"** section

### Step 2: Download Configuration Files

#### For Android:
1. Click on **Android app** (or add if not exists)
2. Download `google-services.json`
3. Replace: `android/app/google-services.json`

#### For iOS:
1. Click on **iOS app** (or add if not exists)
2. Download `GoogleService-Info.plist`
3. Replace: `ios/Runner/GoogleService-Info.plist`

### Step 3: Update firebase_options.dart

Get values from Firebase Console → Project Settings:

1. **Project ID**: `nouritreeets` (or your project ID)
2. **API Key**: From "Your apps" section
3. **App ID**: From "Your apps" section
4. **Storage Bucket**: `nouritreeets.firebasestorage.app`
5. **Auth Domain**: `nouritreeets.firebaseapp.com`

Update `lib/firebase_options.dart` with new values.

---

## Quick Steps Summary

### Using FlutterFire CLI:
```bash
cd nouri_app
flutterfire configure
# Select: nouritreeets project
# Select platforms: Android, iOS
```

### Manual:
1. Download new `google-services.json` from Firebase Console
2. Download new `GoogleService-Info.plist` from Firebase Console
3. Replace files in project
4. Update `firebase_options.dart` with new project values

---

## After Update

1. ✅ Run `flutter clean`
2. ✅ Run `flutter pub get`
3. ✅ Rebuild app
4. ✅ Test Firebase Storage upload

---

## Verify Configuration

### Check firebase_options.dart:
- `projectId` should be: `nouritreeets` (or your new project)
- `storageBucket` should be: `nouritreeets.firebasestorage.app`

### Check google-services.json:
- `project_id` should match new project

### Check GoogleService-Info.plist:
- `PROJECT_ID` should match new project

---

## Important Notes

1. **Storage Bucket**: Make sure Storage is enabled in new Firebase project
2. **Storage Rules**: Update rules in new Firebase project (see `FIREBASE_STORAGE_RULES.md`)
3. **Firebase Auth**: Make sure Authentication is enabled
4. **Firestore**: Make sure Firestore is enabled (if you're using it)

---

## Files to Update

1. ✅ `lib/firebase_options.dart` - Firebase configuration
2. ✅ `android/app/google-services.json` - Android config
3. ✅ `ios/Runner/GoogleService-Info.plist` - iOS config

---

## After Configuration

1. Enable Firebase Storage in new project
2. Update Storage rules (allow `profile_pics/` folder)
3. Test signup with image upload

---

✅ **Use `flutterfire configure` - it's the easiest way!**
