# Quick Azure Deployment - Step by Step

## 🚀 Fastest Way to Deploy Backend to Azure

---

## Step 1: Create Azure App Service (5 minutes)

1. **Go to Azure Portal**: https://portal.azure.com
2. **Click**: "Create a resource" (top left)
3. **Search**: "Web App"
4. **Click**: "Create"

### Fill in the form:

**Basics Tab:**
- **Subscription**: Your subscription
- **Resource Group**: Click "Create new" → Name: `nouri-rg`
- **Name**: `nouri-backend` (must be unique, add numbers if taken)
- **Publish**: Code
- **Runtime stack**: Node.js 18 LTS
- **Operating System**: Linux ✅ (recommended)
- **Region**: Same region as your SQL Database

**Click "Review + create"** → **"Create"**

Wait 2-3 minutes for deployment...

---

## Step 2: Set Environment Variables (2 minutes)

1. **Go to your App Service** (search "nouri-backend" in Azure Portal)
2. **Click**: "Configuration" (left menu)
3. **Click**: "Application settings" tab
4. **Click**: "+ New application setting"

Add these 4 settings:

```
Name: DATABASE_URL
Value: your_azure_sql_connection_string
```

```
Name: JWT_SECRET
Value: your_secret_key_here (any random string, e.g., "my-super-secret-jwt-key-12345")
```

```
Name: NODE_ENV
Value: production
```

```
Name: PORT
Value: 3000
```

5. **Click**: "Save" (top)
6. **Click**: "Continue" when prompted

---

## Step 3: Deploy Code (5 minutes)

### Option A: Using VS Code (Easiest)

1. **Install Extension**: 
   - Open VS Code
   - Extensions → Search "Azure App Service"
   - Install "Azure App Service" by Microsoft

2. **Deploy**:
   - Open `nouri-backend` folder in VS Code
   - Right-click `nouri-backend` folder
   - Select **"Deploy to Web App..."**
   - Sign in to Azure (if needed)
   - Select your App Service: `nouri-backend`
   - Wait for deployment (2-3 minutes)

### Option B: Using Azure Portal

1. **Go to App Service** → **"Deployment Center"**
2. **Source**: Choose "Local Git" or "GitHub"
3. **Follow instructions** to connect your repository

---

## Step 4: Run Prisma Migrations (2 minutes)

1. **Go to App Service** → **"Console"** or **"SSH"**
2. **Run these commands**:

```bash
cd /home/site/wwwroot
npm install
npx prisma generate
npx prisma migrate deploy
```

**OR** run from your local machine:

```bash
cd nouri-backend
# Make sure DATABASE_URL in .env points to Azure SQL
npx prisma migrate deploy
```

---

## Step 5: Test Your Backend (1 minute)

1. **Get your App Service URL**:
   - Go to App Service → "Overview"
   - Copy "URL" (e.g., `https://nouri-backend.azurewebsites.net`)

2. **Test in browser**:
   - Open: `https://YOUR_APP_NAME.azurewebsites.net/api/health`
   - Should see: `{"status":"OK","message":"Nouri Backend is running!"}`

---

## Step 6: Update Flutter App (1 minute)

Open: `nouri_app/lib/api/backend_api.dart`

Change:
```dart
static const String baseUrl = 'https://YOUR_APP_NAME.azurewebsites.net/api';
```

**Example:**
```dart
static const String baseUrl = 'https://nouri-backend.azurewebsites.net/api';
```

**Save and restart Flutter app!**

---

## ✅ Done!

Your backend is now live and accessible from anywhere!

**Test signup/signin from your Flutter app.**

---

## Troubleshooting

### Backend not starting?
- Check **"Log stream"** in Azure Portal
- Look for errors in logs

### Database connection failed?
- Check `DATABASE_URL` in Configuration
- Make sure Azure SQL firewall allows Azure services

### 404 Not Found?
- Make sure you're using `/api/health` (with `/api` prefix)
- Check that routes are correct

---

## Your Backend URL

After deployment:
```
https://YOUR_APP_NAME.azurewebsites.net
```

API endpoints:
- Health: `https://YOUR_APP_NAME.azurewebsites.net/api/health`
- Signup: `https://YOUR_APP_NAME.azurewebsites.net/api/auth/signup`
- Signin: `https://YOUR_APP_NAME.azurewebsites.net/api/auth/signin`

---

🎉 **That's it! Your backend is now on Azure!**
