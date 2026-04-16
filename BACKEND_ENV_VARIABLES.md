# Backend Environment Variables

## Required Environment Variables for Azure Deployment

When deploying to Azure App Service, set these in **Configuration → Application settings**:

---

## ✅ Required Variables

### 1. DATABASE_URL
**Description:** Azure SQL Database connection string  
**Format:**
```
sqlserver://SERVER_NAME.database.windows.net:1433;database=DATABASE_NAME;user=USERNAME;password=PASSWORD;encrypt=true
```

**How to get:**
1. Go to Azure Portal → Your SQL Database
2. Click **"Connection strings"**
3. Copy the **ADO.NET** connection string
4. Replace placeholders:
   - `{your_username}` → Your SQL admin username
   - `{your_password}` → Your SQL admin password

**Example:**
```
sqlserver://nouri-sql.database.windows.net:1433;database=nouri-db;user=nouriadmin;password=MySecurePass123!;encrypt=true
```

---

### 2. JWT_SECRET
**Description:** Secret key for signing JWT authentication tokens  
**Type:** String (any random string, minimum 32 characters recommended)

**How to generate:**
- **Option 1:** Use online generator: https://randomkeygen.com/
- **Option 2:** Use OpenSSL: `openssl rand -base64 32`
- **Option 3:** Use Node.js: `node -e "console.log(require('crypto').randomBytes(32).toString('base64'))"`

**Example:**
```
JWT_SECRET="a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6q7r8s9t0u1v2w3x4y5z6"
```

**⚠️ Important:** 
- Use a strong, random secret
- Never commit this to Git
- Use different secrets for development and production

---

## 🔧 Optional Variables

### 3. JWT_EXPIRES_IN
**Description:** How long JWT tokens are valid  
**Default:** `"7d"` (7 days)  
**Options:** `"1h"`, `"24h"`, `"7d"`, `"30d"`, etc.

**Example:**
```
JWT_EXPIRES_IN="7d"
```

---

### 4. PORT
**Description:** Port number for the server  
**Default:** `3000`  
**Note:** Azure App Service sets this automatically via `PORT` environment variable

**Example:**
```
PORT=3000
```

---

### 5. NODE_ENV
**Description:** Environment mode  
**Default:** `"production"`  
**Options:** `"development"` or `"production"`

**Example:**
```
NODE_ENV="production"
```

---

## 📋 Complete List for Azure Portal

When setting up in Azure App Service → Configuration → Application settings, add these:

| Name | Value | Required |
|------|-------|----------|
| `DATABASE_URL` | Your Azure SQL connection string | ✅ Yes |
| `JWT_SECRET` | Your random secret key | ✅ Yes |
| `JWT_EXPIRES_IN` | `7d` (or your preference) | ❌ No |
| `PORT` | `3000` | ❌ No (Azure sets automatically) |
| `NODE_ENV` | `production` | ❌ No |

---

## 🔐 Security Best Practices

1. ✅ **Never commit `.env` file to Git**
2. ✅ **Use different secrets for dev/prod**
3. ✅ **Use strong, random JWT_SECRET (32+ characters)**
4. ✅ **Store secrets in Azure Key Vault (for production)**
5. ✅ **Enable HTTPS only (Azure provides free SSL)**

---

## 📝 Local Development (.env file)

For local development, create a `.env` file in `nouri-backend` folder:

```env
DATABASE_URL="sqlserver://YOUR_SERVER.database.windows.net:1433;database=YOUR_DB;user=YOUR_USER;password=YOUR_PASS;encrypt=true"
JWT_SECRET="your-local-dev-secret-key"
JWT_EXPIRES_IN="7d"
PORT=3000
NODE_ENV="development"
```

---

## ✅ Quick Setup Checklist

- [ ] Get Azure SQL connection string
- [ ] Generate JWT_SECRET (32+ characters)
- [ ] Set `DATABASE_URL` in Azure Portal
- [ ] Set `JWT_SECRET` in Azure Portal
- [ ] (Optional) Set `JWT_EXPIRES_IN` if different from default
- [ ] (Optional) Set `NODE_ENV=production`
- [ ] Test backend health: `https://YOUR_APP.azurewebsites.net/api/health`

---

## 🆘 Troubleshooting

### "Database connection failed"
- Check `DATABASE_URL` format is correct
- Verify SQL server firewall allows Azure services
- Check username/password are correct

### "JWT_SECRET is not defined"
- Make sure `JWT_SECRET` is set in Azure Portal
- Check for typos in variable name
- Restart App Service after adding variables

### "Invalid or expired token"
- Check `JWT_SECRET` matches between signup and verification
- Verify `JWT_EXPIRES_IN` is set correctly

---

✅ **After setting these variables, restart your Azure App Service!**
