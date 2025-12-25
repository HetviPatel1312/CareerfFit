# 🚀 Quick Deployment Guide

## Deploy Your Backend Online in 5 Minutes

### Step 1: Deploy to Railway (Recommended - Easiest)

1. **Go to [railway.app](https://railway.app)** and sign up with GitHub

2. **Create New Project**
   - Click "New Project"
   - Select "Deploy from GitHub repo"
   - Select your repository
   - **Important**: Set the root directory to `backend` (not the root of your repo)

3. **Add PostgreSQL Database**
   - In Railway dashboard, click "+ New"
   - Select "Database" → "PostgreSQL"
   - Railway automatically sets `DATABASE_URL` environment variable

4. **Set Environment Variables**
   - Go to your backend service → "Variables" tab
   - Add: `GEMINI_API_KEY=your_actual_api_key_here`
   - Railway automatically sets `PORT` and database variables

5. **Deploy**
   - Railway automatically builds and deploys
   - Wait 2-3 minutes for deployment
   - Copy your app URL (e.g., `https://careerfit-backend.up.railway.app`)

### Step 2: Configure Your Phone App

1. **Open the app on your phone**

2. **Go to Settings → Backend Configuration**

3. **Enter your Railway URL**
   - Format: `https://your-app-name.up.railway.app`
   - **Important**: Use `https://` (not `http://`)
   - Don't include `/api` at the end

4. **Test Connection**
   - Click "Test Connection"
   - Should show "✅ Connection successful!"

5. **Save Configuration**
   - Click "Save Configuration"
   - You're done! 🎉

### Step 3: Build and Install App (If Needed)

If you need to rebuild the app:

```bash
cd frontend
flutter build apk --release  # For Android
```

Then install the APK on your phone.

---

## ✅ That's It!

Now your app works on your phone **without running the backend locally**!

- ✅ Backend runs 24/7 in the cloud
- ✅ No need to keep your computer running
- ✅ Works from anywhere with internet
- ✅ Database is managed automatically

---

## 🐛 Troubleshooting

### "Connection Failed"
- Make sure you're using `https://` (not `http://`)
- Check that Railway deployment completed successfully
- Verify `GEMINI_API_KEY` is set in Railway

### "Backend Not Found"
- Check Railway logs for errors
- Make sure database is connected
- Verify environment variables are set

### Need Help?
- Railway Docs: https://docs.railway.app
- Check `DEPLOYMENT_GUIDE.md` for detailed instructions

