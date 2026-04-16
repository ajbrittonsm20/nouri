# Azure SQL Database Connection String

## Prisma Format (for DATABASE_URL)

### Format:
```
sqlserver://SERVER_NAME.database.windows.net:1433;database=DATABASE_NAME;user=USERNAME;password=PASSWORD;encrypt=true
```

---

## Step-by-Step: Get Your Connection String

### Step 1: Get Connection Details from Azure Portal

1. Go to: https://portal.azure.com
2. Navigate to your **SQL Database**
3. Click **"Connection strings"** (left menu)
4. You'll see different formats - we need the **ADO.NET** format

### Step 2: Extract Information

From the ADO.NET connection string, you'll see:
```
Server=tcp:YOUR_SERVER.database.windows.net,1433;Initial Catalog=YOUR_DATABASE;Persist Security Info=False;User ID={your_username};Password={your_password};MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;
```

### Step 3: Convert to Prisma Format

Replace:
- `YOUR_SERVER` → Your SQL server name (e.g., `nouri-sql`)
- `YOUR_DATABASE` → Your database name (e.g., `nouri-db`)
- `{your_username}` → Your SQL admin username (remove the `{}`)
- `{your_password}` → Your SQL admin password (remove the `{}`)

---

## Example Connection Strings

### Example 1: Basic Setup
```
sqlserver://nouri-sql.database.windows.net:1433;database=nouri-db;user=nouriadmin;password=MySecurePass123!;encrypt=true
```

### Example 2: With Special Characters in Password
If your password has special characters, URL encode them:
- `@` becomes `%40`
- `#` becomes `%23`
- `$` becomes `%24`
- `%` becomes `%25`
- `&` becomes `%26`
- `+` becomes `%2B`
- `=` becomes `%3D`
- `?` becomes `%3F`

**Example:**
- Password: `My@Pass#123`
- Encoded: `My%40Pass%23123`
- Connection string:
```
sqlserver://nouri-sql.database.windows.net:1433;database=nouri-db;user=nouriadmin;password=My%40Pass%23123;encrypt=true
```

---

## Complete Example

### Your Azure SQL Details:
- **Server name:** `nouri-sql-server.database.windows.net`
- **Database name:** `nouri-database`
- **Username:** `nouriadmin`
- **Password:** `MySecurePassword123!`

### Connection String:
```
sqlserver://nouri-sql-server.database.windows.net:1433;database=nouri-database;user=nouriadmin;password=MySecurePassword123!;encrypt=true
```

---

## For Azure Portal Configuration

When setting in **Azure App Service → Configuration → Application settings**:

**Name:** `DATABASE_URL`

**Value:** 
```
sqlserver://YOUR_SERVER.database.windows.net:1433;database=YOUR_DATABASE;user=YOUR_USERNAME;password=YOUR_PASSWORD;encrypt=true
```

**⚠️ Important:**
- Don't include quotes in Azure Portal
- Replace all placeholders with your actual values
- Make sure password is URL-encoded if it has special characters

---

## Quick Reference

| Part | Description | Example |
|------|-------------|---------|
| `sqlserver://` | Protocol | Always starts with this |
| `SERVER_NAME.database.windows.net` | Your SQL server | `nouri-sql.database.windows.net` |
| `:1433` | Port | Always `:1433` |
| `database=` | Database name | `database=nouri-db` |
| `user=` | SQL username | `user=nouriadmin` |
| `password=` | SQL password | `password=MyPass123!` |
| `encrypt=true` | Encryption | Always `encrypt=true` |

---

## Troubleshooting

### "Connection timeout"
- Check firewall rules allow Azure services
- Verify server name is correct

### "Login failed"
- Check username and password are correct
- Make sure username doesn't include `@server` part
- URL-encode special characters in password

### "Database not found"
- Verify database name is correct
- Check database exists in Azure Portal

---

## Security Notes

1. ✅ **Never commit connection strings to Git**
2. ✅ **Use Azure Key Vault for production**
3. ✅ **Enable firewall rules in Azure SQL**
4. ✅ **Use strong passwords**
5. ✅ **Rotate passwords regularly**

---

## Test Your Connection String

After setting `DATABASE_URL` in Azure Portal, test it:

1. Go to App Service → **"Console"** or **"SSH"**
2. Run:
```bash
cd /home/site/wwwroot
npx prisma db pull
```

If it works, your connection string is correct!

---

✅ **Copy the format above and replace with your actual Azure SQL details!**
