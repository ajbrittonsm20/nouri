# Fix npm Integrity Checksum Error

## Problem
Azure deployment fails with:
```
npm error Invalid response body while trying to fetch https://registry.npmjs.org/@prisma%2fclient: sha512-... integrity checksum failed
```

## Solution

### Option 1: Regenerate package-lock.json (Recommended)

1. **Delete existing package-lock.json:**
   ```bash
   cd nouri-backend
   rm package-lock.json
   # Or on Windows:
   del package-lock.json
   ```

2. **Clear npm cache:**
   ```bash
   npm cache clean --force
   ```

3. **Reinstall and regenerate package-lock.json:**
   ```bash
   npm install
   ```

4. **Commit the new package-lock.json:**
   ```bash
   git add package-lock.json
   git commit -m "Fix: Regenerate package-lock.json to resolve integrity error"
   git push
   ```

### Option 2: Update Prisma packages

The error is specifically with `@prisma/client`. Try updating:

```bash
cd nouri-backend
npm update @prisma/client prisma
npm install
git add package-lock.json
git commit -m "Update Prisma packages"
git push
```

### Option 3: Add build script to clear cache

Add to `package.json`:
```json
"scripts": {
  "prebuild": "npm cache clean --force || true",
  "build": "tsc"
}
```

---

## What I Fixed

1. ✅ **Removed `package-lock.json` from `.gitignore`**
   - This ensures Azure uses the correct, committed version
   - Prevents integrity mismatches

2. ✅ **Created fix guide** with multiple solutions

---

## Next Steps

1. **Regenerate package-lock.json locally:**
   ```bash
   cd nouri-backend
   rm package-lock.json
   npm cache clean --force
   npm install
   ```

2. **Commit and push:**
   ```bash
   git add package-lock.json .gitignore
   git commit -m "Fix npm integrity error - regenerate package-lock.json"
   git push
   ```

3. **Azure will redeploy automatically** and should succeed

---

## Why This Happens

- Package registry updated the package but package-lock.json has old checksum
- Network issues during previous install corrupted the lock file
- npm cache has stale data

---

✅ **After regenerating package-lock.json, the deployment should succeed!**
