# Setup Firebase Storage - Create Bucket in Cloud

## The Problem
Error: "Object does not exist at location" (404)
This means Firebase Storage bucket is not created/enabled yet.

---

## ✅ Solution: Enable Firebase Storage

### Step 1: Go to Firebase Console
1. Open: https://console.firebase.google.com
2. Select your project: **nouri-2a44a**

### Step 2: Enable Storage
1. Click **Storage** in the left menu
2. If you see **"Get started"** button, click it
3. If Storage is already enabled, skip to Step 3

### Step 3: Choose Storage Location
1. Select a **location** for your Storage bucket:
   - Choose closest to your users (e.g., `us-central`, `europe-west`, `asia-southeast1`)
   - Click **Next**

### Step 4: Set Up Security Rules
1. Choose **"Start in test mode"** (we'll update rules after)
2. Click **Done**
3. Storage bucket will be created!

---

## Step 5: Update Storage Rules

After Storage is enabled, update the rules:

1. Go to **Storage** → **Rules** tab
2. Replace with:

```javascript
rules_version = '2';

service firebase.storage {
  match /b/{bucket}/o {
    // Profile pictures - allow during signup (unauthenticated)
    match /profile_pics/{fileName} {
      allow read: if true;  // Anyone can read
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

3. Click **Publish**

---

## Verify Storage is Enabled

### Check 1: Storage Page
- Go to Firebase Console → Storage
- You should see the Storage interface (not "Get started")

### Check 2: Storage Bucket
- Firebase Console → Project Settings → General
- Scroll to "Your apps"
- Check **Storage bucket**: Should show `nouri-2a44a.firebasestorage.app`

### Check 3: Files Tab
- Go to Storage → Files tab
- Should show empty folder structure (ready for uploads)

---

## After Setup

1. ✅ Storage bucket created
2. ✅ Rules updated
3. ✅ Try signup with image again
4. ✅ Image should upload to `profile_pics/` folder

---

## Quick Checklist

- [ ] Opened Firebase Console
- [ ] Selected project: **nouri-2a44a**
- [ ] Clicked **Storage** in left menu
- [ ] Clicked **"Get started"** (if shown)
- [ ] Selected Storage location
- [ ] Chose "Start in test mode"
- [ ] Clicked **Done**
- [ ] Updated Storage rules (see Step 5)
- [ ] Clicked **Publish** on rules
- [ ] Verified Storage is enabled

---

## Important Notes

1. **Storage Location**: Choose wisely - can't change later easily
2. **Test Mode**: Allows all reads/writes for 30 days, then you need rules
3. **Rules**: Must allow `profile_pics/` folder for unauthenticated uploads

---

## If Storage is Already Enabled

If you see the Storage interface (not "Get started"):

1. Go to **Storage** → **Rules**
2. Update rules (see Step 5 above)
3. Click **Publish**
4. Try upload again

---

✅ **After completing these steps, Firebase Storage will be ready and image uploads will work!**
