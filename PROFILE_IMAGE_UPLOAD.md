# Profile Image Upload Feature ✅

## What Was Implemented

### 1. **Firebase Storage Integration**
- ✅ Profile images are uploaded to Firebase Storage
- ✅ Images stored in `profile_pics/` folder
- ✅ Unique filename using timestamp: `profile_<timestamp>.<ext>`

### 2. **Signup Flow Updated**
- ✅ Image upload happens during signup
- ✅ Image is uploaded to Firebase Storage first
- ✅ Download URL is retrieved
- ✅ URL is sent to backend API
- ✅ Backend stores URL in SQL database

### 3. **Backend Integration**
- ✅ Backend accepts `image` parameter in signup
- ✅ Image URL stored in `users.image` field
- ✅ Defaults to empty string if no image provided

---

## How It Works

### Signup Flow:
1. User selects profile image (Question 3)
2. User completes all signup questions
3. On submit:
   - **Step 1**: Upload image to Firebase Storage (`profile_pics/` folder)
   - **Step 2**: Get download URL from Firebase
   - **Step 3**: Call backend API with image URL
   - **Step 4**: Backend stores URL in SQL database
   - **Step 5**: User account created with profile image

---

## Firebase Storage Structure

```
Firebase Storage
└── profile_pics/
    ├── profile_1234567890.jpg
    ├── profile_1234567891.png
    └── profile_1234567892.jpg
```

**File naming**: `profile_<timestamp>.<extension>`
- Example: `profile_1706256000000.jpg`

---

## Code Changes

### Flutter (`signup_page.dart`):
1. Added Firebase Storage import
2. Created `_uploadProfileImageToFirebase()` function
3. Updated `_submitForm()` to upload image before API call
4. Passes image URL to `BackendAPI.signUp()`

### Backend API (`backend_api.dart`):
1. Added optional `imageUrl` parameter to `signUp()` method
2. Includes image URL in request body if provided

### Backend Controller (`authController.ts`):
- ✅ Already accepts `image` from request body
- ✅ Stores in database: `image: image || ''`

---

## Testing

### Test Signup with Image:
1. Start signup flow
2. Question 0: Enter first name, last name
3. Question 1: Enter email, password
4. Question 2: Enter location
5. **Question 3: Select profile image** ← Image upload happens here
6. Continue through remaining questions
7. Submit form
8. Image should:
   - Upload to Firebase Storage
   - URL stored in SQL database
   - Visible in user profile

### Test Signup without Image:
- Image is optional
- If no image selected, `image` field will be empty string
- User can still complete signup

---

## Error Handling

- ✅ If image upload fails, signup is cancelled
- ✅ Error message shown to user
- ✅ Loading dialog closed on error
- ✅ User can retry

---

## Important Notes

1. **Firebase Storage Rules**: Make sure Firebase Storage allows uploads to `profile_pics/` folder
2. **Image Size**: Consider adding image compression for large files
3. **File Types**: Currently accepts any image type (jpg, png, etc.)
4. **Network**: Requires internet connection for Firebase Storage upload

---

## Firebase Storage Rules (Recommended)

Add to Firebase Console → Storage → Rules:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Profile pictures - authenticated users can upload/read
    match /profile_pics/{fileName} {
      allow read: if true; // Anyone can read profile pics
      allow write: if request.auth != null; // Only authenticated users can upload
    }
  }
}
```

---

## Future Enhancements

- [ ] Add image compression before upload
- [ ] Add image cropping functionality
- [ ] Add progress indicator for upload
- [ ] Add ability to update profile image later
- [ ] Add image validation (size, format)

---

## Files Modified

1. `lib/views/loginPage/signup_page.dart` - Added image upload function
2. `lib/api/backend_api.dart` - Added imageUrl parameter
3. Backend already supports image (no changes needed)

---

✅ **Profile Image Upload Complete!** Images are now uploaded to Firebase Storage and URLs stored in SQL database!
