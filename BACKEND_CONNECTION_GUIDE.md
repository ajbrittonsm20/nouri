# Backend Connection Guide

## Problem: Network Error / Socket Connection Failed

This happens when the Flutter app can't connect to your backend server.

---

## ✅ Solution: Update Backend URL

### Step 1: Find Your Computer's IP Address

**Windows:**
```bash
ipconfig
```
Look for "IPv4 Address" (e.g., `10.51.206.153`)

**Mac/Linux:**
```bash
ifconfig
# or
ip addr
```

### Step 2: Update `backend_api.dart`

Open: `nouri_app/lib/api/backend_api.dart`

Update the `baseUrl`:
```dart
static const String baseUrl = 'http://YOUR_IP_ADDRESS:3000/api';
```

**Example:**
- If your IP is `10.51.206.153`, use: `http://10.51.206.153:3000/api`
- If your IP is `192.168.1.100`, use: `http://192.168.1.100:3000/api`

---

## ✅ Step 3: Make Sure Backend Server is Running

1. Open terminal in `nouri-backend` folder
2. Run:
   ```bash
   npm start
   # or
   npm run dev
   ```
3. You should see: `Server running on port 3000`

---

## ✅ Step 4: Check Firewall

Your computer's firewall might be blocking connections.

**Windows:**
1. Go to Windows Defender Firewall
2. Allow Node.js through firewall
3. Or temporarily disable firewall to test

**Mac:**
1. System Preferences → Security & Privacy → Firewall
2. Allow Node.js

---

## ✅ Step 5: Verify Connection

1. On your phone/device, open browser
2. Go to: `http://YOUR_IP:3000/api/auth/health`
3. Should see: `{"status":"ok"}` or similar

If this doesn't work, the backend isn't accessible from your device.

---

## Different Scenarios

### Physical Device (Your Phone)
- Use: `http://YOUR_COMPUTER_IP:3000/api`
- Example: `http://10.51.206.153:3000/api`
- **Important:** Phone and computer must be on the same WiFi network

### Android Emulator
- Use: `http://10.0.2.2:3000/api`
- This is a special IP that emulator uses to access host machine

### iOS Simulator
- Use: `http://localhost:3000/api`
- Simulator runs on same machine as backend

---

## Troubleshooting

### Error: "Connection refused"
- Backend server is not running
- Start backend: `npm start` in `nouri-backend` folder

### Error: "Timeout"
- Firewall blocking connection
- Phone and computer not on same network
- Check IP address is correct

### Error: "Network is unreachable"
- Wrong IP address
- Phone and computer on different networks
- Check WiFi connection

---

## Quick Fix Checklist

- [ ] Backend server is running (`npm start`)
- [ ] Updated `baseUrl` in `backend_api.dart` with correct IP
- [ ] Phone and computer on same WiFi network
- [ ] Firewall allows Node.js connections
- [ ] Test connection in browser: `http://YOUR_IP:3000/api/auth/health`

---

## Current Configuration

Your current IP: **10.51.206.153**

Update `backend_api.dart`:
```dart
static const String baseUrl = 'http://10.51.206.153:3000/api';
```

---

✅ **After updating, restart your Flutter app!**
