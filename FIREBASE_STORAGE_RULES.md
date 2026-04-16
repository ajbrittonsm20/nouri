# Firebase Storage Rules - Quick Fix

## Current Rules (Blocking Everything)
Your current rules block all uploads:
```javascript
allow read, write: if false;
```

## ✅ Updated Rules (Allow Profile Pics)

Replace your Firebase Storage rules with this:

```javascript
rules_version = '2';

service firebase.storage {
  match /b/{bucket}/o {
    // Profile pictures - allow during signup (unauthenticated)
    match /profile_pics/{fileName} {
      allow read: if true;  // Anyone can read profile pics
      allow write: if request.resource.size < 10 * 1024 * 1024 && // 10MB limit
                      request.resource.contentType.matches('image/.*'); // Only images
    }
    
    // Other folders require authentication
    match /{allPaths=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

---

## How to Update

1. Go to **Firebase Console**: https://console.firebase.google.com
2. Select project: **nouri-2a44a**
3. Click **Storage** → **Rules** tab
4. **Replace** all existing rules with the code above
5. Click **Publish**

---

## What This Does

✅ **Allows** unauthenticated uploads to `profile_pics/` folder (for signup)
✅ **Allows** anyone to read profile pictures
✅ **Limits** file size to 10MB
✅ **Only** allows image files
✅ **Protects** other folders (require authentication)

---

## After Updating

1. Rules take effect immediately
2. Try signup with image again
3. Should upload successfully!

---

⚠️ **Note**: For production, you may want stricter rules, but this works for signup flow.
