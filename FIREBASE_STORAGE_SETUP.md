# Firebase Storage Setup Guide

## Error: "object-not-found" Fix

This error usually means Firebase Storage rules are blocking the upload or the bucket isn't configured.

---

## Solution 1: Update Firebase Storage Rules

### Step 1: Go to Firebase Console
1. Open https://console.firebase.google.com
2. Select your project: **nouri-2a44a**
3. Go to **Storage** in left menu
4. Click on **Rules** tab

### Step 2: Update Rules

**For Development (Allow all uploads):**
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Allow read/write to profile_pics folder
    match /profile_pics/{fileName} {
      allow read: if true;  // Anyone can read
      allow write: if true; // Anyone can write (for signup)
    }
    
    // Other folders can have different rules
    match /{allPaths=**} {
      allow read, write: if request.auth != null; // Authenticated users only
    }
  }
}
```

**For Production (More Secure):**
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Profile pictures - allow public read, authenticated write
    match /profile_pics/{fileName} {
      allow read: if true; // Anyone can read profile pics
      allow write: if request.auth != null || 
                      request.resource.size < 5 * 1024 * 1024; // 5MB limit, allow during signup
    }
    
    // Other storage paths
    match /{allPaths=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### Step 3: Publish Rules
1. Click **Publish** button
2. Rules will be active immediately

---

## Solution 2: Verify Storage Bucket

### Check Storage Bucket Name:
1. Firebase Console → Project Settings → General
2. Scroll to "Your apps" section
3. Check **Storage bucket** name: `nouri-2a44a.firebasestorage.app`

### Verify Storage is Enabled:
1. Firebase Console → Storage
2. If you see "Get started", click it to enable Storage
3. Choose a location for your bucket
4. Start in test mode (you can update rules later)

---

## Solution 3: Alternative - Upload After Signup

If Storage rules are too restrictive, we can upload the image AFTER user is created:

1. User signs up (without image)
2. Get user ID from backend
3. Upload image with user ID as filename
4. Update user record with image URL

**This requires:**
- User to be authenticated first
- Backend endpoint to update user image
- More complex flow

---

## Current Implementation

The code uploads to: `profile_pics/profile_<timestamp>.<ext>`

**Path structure:**
```
Firebase Storage
└── profile_pics/
    └── profile_1706256000000.jpg
```

---

## Testing

### Test Storage Rules:
1. Update rules in Firebase Console
2. Try signup with image again
3. Check Firebase Console → Storage → Files
4. Should see image in `profile_pics/` folder

### Check Upload:
- Open Firebase Console → Storage
- Navigate to `profile_pics/` folder
- Should see uploaded images

---

## Common Issues

### Issue 1: "object-not-found"
**Cause:** Storage rules blocking or bucket not configured
**Fix:** Update Storage rules (see Solution 1)

### Issue 2: "unauthorized"
**Cause:** Storage rules require authentication
**Fix:** Allow unauthenticated writes for `profile_pics/` folder

### Issue 3: "canceled"
**Cause:** Network timeout or user cancelled
**Fix:** Check internet connection, increase timeout

### Issue 4: Storage bucket not found
**Cause:** Storage not enabled in Firebase project
**Fix:** Enable Storage in Firebase Console

---

## Recommended Rules for Signup

Since users aren't authenticated during signup, use these rules:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Profile pics - allow during signup (unauthenticated)
    match /profile_pics/{fileName} {
      allow read: if true;
      allow write: if request.resource.size < 10 * 1024 * 1024 && // 10MB limit
                      request.resource.contentType.matches('image/.*');
    }
  }
}
```

This allows:
- ✅ Anyone to read profile pictures
- ✅ Anyone to upload images (for signup)
- ✅ 10MB file size limit
- ✅ Only image files allowed

---

## Next Steps

1. ✅ Update Firebase Storage rules (see Solution 1)
2. ✅ Verify Storage is enabled
3. ✅ Test signup with image
4. ✅ Check Firebase Console for uploaded files

---

## Quick Fix

**For immediate testing, use these permissive rules:**

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read, write: if true;
    }
  }
}
```

⚠️ **Warning:** These rules allow anyone to read/write. Only use for development!

---

After updating rules, try signup again. The image should upload successfully!
