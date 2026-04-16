# Deploy Backend to Azure App Service

## Overview
Deploy your Node.js/Express backend to Azure App Service so it's accessible from anywhere.

---

## Prerequisites

1. ✅ Azure account (you already have one)
2. ✅ Azure SQL Database (already created)
3. ✅ Node.js backend code ready
4. ✅ Azure CLI installed (optional, but helpful)

---

## Step 1: Prepare Backend for Production

### 1.1 Create `.env` file for Azure

Your `.env` file should have:
```env
DATABASE_URL="your_azure_sql_connection_string"
JWT_SECRET="your_jwt_secret_key"
PORT=3000
NODE_ENV=production
```

### 1.2 Update `package.json` (if needed)

Make sure you have:
- `build` script: `"build": "tsc"`
- `start` script: `"start": "node dist/index.js"`

---

## Step 2: Deploy to Azure App Service

### Option A: Using Azure Portal (Easiest)

#### 2.1 Create App Service

1. Go to: https://portal.azure.com
2. Click **"Create a resource"**
3. Search for **"Web App"**
4. Click **"Create"**

#### 2.2 Configure App Service

**Basics Tab:**
- **Subscription**: Your subscription
- **Resource Group**: Create new or use existing
- **Name**: `nouri-backend` (or your preferred name)
- **Publish**: Code
- **Runtime stack**: Node.js 18 LTS (or latest)
- **Operating System**: Linux (recommended) or Windows
- **Region**: Same as your SQL Database (for lower latency)

**Click "Review + create"** → **"Create"**

#### 2.3 Configure Environment Variables

1. Go to your App Service
2. Click **"Configuration"** → **"Application settings"**
3. Add these environment variables:

```
DATABASE_URL = your_azure_sql_connection_string
JWT_SECRET = your_jwt_secret_key
NODE_ENV = production
PORT = 3000
```

4. Click **"Save"**

#### 2.4 Deploy Code

**Option 1: Using VS Code (Easiest)**
1. Install "Azure App Service" extension in VS Code
2. Right-click your `nouri-backend` folder
3. Select **"Deploy to Web App"**
4. Select your App Service
5. Wait for deployment

**Option 2: Using Git**
1. In App Service → **"Deployment Center"**
2. Choose **"Local Git"** or **"GitHub"**
3. Follow instructions to push code

**Option 3: Using Azure CLI**
```bash
# Install Azure CLI first: https://aka.ms/installazurecliwindows

# Login
az login

# Create deployment
cd nouri-backend
az webapp up --name nouri-backend --resource-group YOUR_RESOURCE_GROUP --runtime "NODE:18-lts"
```

---

### Option B: Using Azure CLI (Advanced)

```bash
# 1. Login to Azure
az login

# 2. Create Resource Group (if not exists)
az group create --name nouri-backend-rg --location eastus

# 3. Create App Service Plan
az appservice plan create \
  --name nouri-backend-plan \
  --resource-group nouri-backend-rg \
  --sku FREE \
  --is-linux

# 4. Create Web App
az webapp create \
  --name nouri-backend \
  --resource-group nouri-backend-rg \
  --plan nouri-backend-plan \
  --runtime "NODE:18-lts"

# 5. Set environment variables
az webapp config appsettings set \
  --name nouri-backend \
  --resource-group nouri-backend-rg \
  --settings \
    DATABASE_URL="your_connection_string" \
    JWT_SECRET="your_secret" \
    NODE_ENV="production"

# 6. Deploy code
cd nouri-backend
az webapp up --name nouri-backend --resource-group nouri-backend-rg
```

---

## Step 3: Build and Deploy

### 3.1 Build TypeScript

```bash
cd nouri-backend
npm install
npm run build
```

### 3.2 Deploy Files

You need to deploy:
- `dist/` folder (compiled JavaScript)
- `node_modules/` (or let Azure install)
- `package.json`
- `prisma/` folder
- `.env` (or set in Azure Portal)

**Important:** Azure will run `npm install` and `npm start` automatically.

---

## Step 4: Run Prisma Migrations

After deployment, run Prisma migrations:

### Option 1: Using Azure Cloud Shell

1. Go to Azure Portal → Your App Service
2. Click **"Console"** or **"SSH"**
3. Run:
```bash
cd /home/site/wwwroot
npm install
npx prisma generate
npx prisma migrate deploy
```

### Option 2: Using Local Terminal

```bash
# Set DATABASE_URL in your local .env
# Then run:
cd nouri-backend
npx prisma migrate deploy
```

---

## Step 5: Update Flutter App

Update `backend_api.dart`:

```dart
static const String baseUrl = 'https://nouri-backend.azurewebsites.net/api';
// Replace 'nouri-backend' with your App Service name
```

---

## Step 6: Test Deployment

1. Open browser: `https://YOUR_APP_NAME.azurewebsites.net/api/health`
2. Should see: `{"status":"OK","message":"Nouri Backend is running!"}`

---

## Troubleshooting

### Error: "Cannot find module"
- Make sure `node_modules` is deployed
- Or let Azure install: Remove `node_modules` from `.gitignore` temporarily

### Error: "Database connection failed"
- Check `DATABASE_URL` in Azure Portal → Configuration
- Make sure Azure SQL allows Azure services (firewall rule)

### Error: "Prisma Client not generated"
- Add to `package.json` scripts:
  ```json
  "postinstall": "prisma generate"
  ```

### App Service not starting
- Check **"Log stream"** in Azure Portal
- Check **"Deployment logs"**

---

## Free Tier Limits

Azure App Service Free Tier:
- ✅ 1 GB storage
- ✅ 60 minutes compute/day
- ✅ Good for development/testing
- ⚠️ App sleeps after inactivity (first request may be slow)

**For production, use Basic tier ($13/month)**

---

## Security Notes

1. ✅ Use HTTPS (Azure provides free SSL)
2. ✅ Store secrets in Azure Key Vault (for production)
3. ✅ Enable CORS only for your Flutter app domain
4. ✅ Use strong `JWT_SECRET`

---

## Quick Checklist

- [ ] App Service created
- [ ] Environment variables set (DATABASE_URL, JWT_SECRET)
- [ ] Code deployed
- [ ] Prisma migrations run
- [ ] Health check works: `https://YOUR_APP.azurewebsites.net/api/health`
- [ ] Flutter app updated with new URL
- [ ] Test signup/signin from Flutter app

---

## Your App Service URL

After deployment, your backend URL will be:
```
https://YOUR_APP_NAME.azurewebsites.net
```

Update Flutter app:
```dart
static const String baseUrl = 'https://YOUR_APP_NAME.azurewebsites.net/api';
```

---

✅ **Once deployed, your backend will be accessible from anywhere!**
