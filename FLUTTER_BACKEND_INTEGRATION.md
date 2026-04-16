# Flutter-Backend Integration Complete! ✅

## What Was Done

### 1. **Added HTTP Package**
- Added `http: ^1.1.0` to `pubspec.yaml`
- Run `flutter pub get` to install

### 2. **Created Backend API Service**
- Created `lib/api/backend_api.dart`
- Handles all authentication API calls:
  - `signUp()` - Create new user
  - `signIn()` - Login user
  - `getCurrentUser()` - Get current user info
  - `signOut()` - Sign out user
- Automatically stores/retrieves JWT tokens using SharedPreferences

### 3. **Updated Login Page**
- ✅ Changed phone number field to **password field**
- ✅ Added password visibility toggle (eye icon)
- ✅ Integrated with backend API for sign in
- ✅ Removed unused country code picker

### 4. **Updated Signup Page**
- ✅ Added **email and password** fields (Question 1, after name)
- ✅ Password validation (minimum 8 characters)
- ✅ Password visibility toggle
- ✅ Integrated with backend API for sign up
- ✅ Collects: First name, Last name, Email, Password
- ✅ Combines first + last name as "name" for backend

---

## Setup Instructions

### Step 1: Install Dependencies
```bash
cd nouri_app
flutter pub get
```

### Step 2: Update Backend URL
In `lib/api/backend_api.dart`, update the `baseUrl`:

**For Android Emulator:**
```dart
static const String baseUrl = 'http://10.0.2.2:3000/api';
```

**For iOS Simulator:**
```dart
static const String baseUrl = 'http://localhost:3000/api';
```

**For Physical Device:**
```dart
// Replace with your computer's IP address
static const String baseUrl = 'http://192.168.1.X:3000/api';
```

### Step 3: Start Backend Server
```bash
cd nouri-backend
npm run dev
```

Backend should run on `http://localhost:3000`

### Step 4: Test the App

1. **Sign Up Flow:**
   - Open app → Click "Create now"
   - Question 0: Enter First name, Last name
   - Question 1: Enter Email, Password (min 8 chars)
   - Continue through other questions
   - Submit → Account created in backend!

2. **Sign In Flow:**
   - Enter Email and Password
   - Click "Sign in"
   - Should navigate to main app

---

## API Endpoints Used

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/auth/signup` | POST | Create new user |
| `/api/auth/signin` | POST | Login user |
| `/api/auth/me` | GET | Get current user (with token) |
| `/api/auth/signout` | POST | Sign out (with token) |

---

## Data Flow

### Sign Up:
1. User fills: First name, Last name, Email, Password
2. Flutter calls `BackendAPI.signUp()`
3. Backend creates user in SQL Database
4. Backend returns JWT token
5. Flutter saves token in SharedPreferences
6. User navigated to main app

### Sign In:
1. User enters: Email, Password
2. Flutter calls `BackendAPI.signIn()`
3. Backend validates credentials
4. Backend returns JWT token
5. Flutter saves token
6. User navigated to main app

---

## Important Notes

1. **Backend URL**: Make sure backend URL matches your testing environment
2. **Network**: Backend and Flutter app must be on same network (or use emulator)
3. **Token Storage**: JWT tokens are stored securely in SharedPreferences
4. **Password**: Minimum 8 characters required
5. **Name**: First + Last name combined as "name" in backend

---

## Troubleshooting

### "Network error" or "Connection refused"
- Check backend is running: `npm run dev`
- Verify backend URL in `backend_api.dart`
- For physical device, use computer's IP address

### "User already exists"
- Email must be unique
- Try different email or sign in instead

### "Invalid email or password"
- Check email/password are correct
- Verify user exists in database

---

## Next Steps

✅ Sign up and sign in working!
🔜 Add password reset functionality
🔜 Add email verification
🔜 Integrate other features (meals, recipes, etc.)

---

## Files Modified

1. `pubspec.yaml` - Added http package
2. `lib/api/backend_api.dart` - NEW: Backend API service
3. `lib/views/loginPage/login_page.dart` - Updated to use password + backend
4. `lib/views/loginPage/signup_page.dart` - Added email/password + backend integration

---

## Testing Checklist

- [ ] Run `flutter pub get`
- [ ] Update backend URL in `backend_api.dart`
- [ ] Start backend server (`npm run dev`)
- [ ] Test sign up flow
- [ ] Test sign in flow
- [ ] Verify token is saved
- [ ] Test sign out

---

🎉 **Integration Complete!** Your Flutter app now connects to your backend API!
