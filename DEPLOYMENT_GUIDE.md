# 🚀 Deployment Guide - Deploy Your App Online

This guide will help you deploy your CareerFit app so you can use it on your phone **without running the backend locally**.

## 📋 Overview

You have two main components:
1. **Backend** (Spring Boot + PostgreSQL) - Needs to be deployed to a cloud service
2. **Frontend** (Flutter App) - Can be installed on your phone and configured to use the deployed backend

---

## 🎯 Quick Start - Recommended: Railway.app (Easiest)

Railway is the easiest option for deploying Spring Boot apps with PostgreSQL.

### Step 1: Deploy Backend to Railway

1. **Sign up for Railway**
   - Go to [railway.app](https://railway.app)
   - Sign up with GitHub (free tier available)

2. **Create New Project**
   - Click "New Project"
   - Select "Deploy from GitHub repo"
   - Connect your repository
   - Select the `backend` folder

3. **Add PostgreSQL Database**
   - In your Railway project, click "+ New"
   - Select "Database" → "PostgreSQL"
   - Railway will automatically create a database

4. **Configure Environment Variables**
   - Go to your backend service → "Variables"
   - Add these environment variables:
     ```
     DATABASE_URL=<automatically set by Railway>
     GEMINI_API_KEY=your_gemini_api_key_here
     PORT=8080
     ```
   - Railway automatically provides `DATABASE_URL`, so you don't need to set it manually

5. **Update application.properties for Production**
   - Railway will automatically set the database connection
   - You may need to update `backend/src/main/resources/application.properties`:
     ```properties
     # Use environment variables for production
     spring.datasource.url=${DATABASE_URL}
     spring.datasource.username=${PGUSER}
     spring.datasource.password=${PGPASSWORD}
     ```

6. **Deploy**
   - Railway will automatically build and deploy your app
   - Wait for deployment to complete
   - Your backend will be available at: `https://your-app-name.up.railway.app`

### Step 2: Configure Your Flutter App

1. **Get Your Backend URL**
   - In Railway, go to your backend service
   - Copy the public URL (e.g., `https://careerfit-backend.up.railway.app`)

2. **Update App Configuration**
   - Open the app on your phone
   - Go to Settings → Backend Configuration
   - Enter your Railway URL: `https://careerfit-backend.up.railway.app`
   - Click "Test Connection" to verify
   - Click "Save Configuration"

3. **Build and Install App**
   ```bash
   cd frontend
   flutter build apk --release  # For Android
   # or
   flutter build ios --release   # For iOS
   ```
   - Install the APK on your phone (Android) or use TestFlight (iOS)

---

## 🌐 Alternative Deployment Options

### Option 2: Render.com (Free Tier Available)

1. **Create Account**
   - Go to [render.com](https://render.com)
   - Sign up (free tier available)

2. **Deploy Backend**
   - Click "New" → "Web Service"
   - Connect your GitHub repository
   - Select the `backend` folder
   - Build Command: `mvn clean package`
   - Start Command: `java -jar target/career-pathway-0.0.1-SNAPSHOT.jar`
   - Add PostgreSQL database from Render dashboard

3. **Configure Environment Variables**
   ```
   DATABASE_URL=<provided by Render>
   GEMINI_API_KEY=your_key
   ```

4. **Get Your URL**
   - Render will provide: `https://your-app.onrender.com`

### Option 3: Heroku (Paid, but reliable)

1. **Install Heroku CLI**
   ```bash
   # Download from heroku.com
   ```

2. **Create Heroku App**
   ```bash
   cd backend
   heroku create your-app-name
   heroku addons:create heroku-postgresql:hobby-dev
   ```

3. **Set Environment Variables**
   ```bash
   heroku config:set GEMINI_API_KEY=your_key
   ```

4. **Deploy**
   ```bash
   git push heroku main
   ```

### Option 4: AWS / Google Cloud / Azure

These require more setup but offer more control. See cloud provider documentation.

---

## 🔧 Backend Configuration Updates

You may need to update your backend for production:

### Update `application.properties` for Cloud Deployment

```properties
# Use environment variables for database (Railway/Render set these automatically)
spring.datasource.url=${DATABASE_URL:jdbc:postgresql://localhost:5432/careerfit}
spring.datasource.username=${PGUSER:postgres}
spring.datasource.password=${PGPASSWORD:postgres}

# Server port (cloud providers usually set PORT env var)
server.port=${PORT:8080}

# CORS - Update for production
cors.allowed-origins=${CORS_ORIGINS:*}
```

### Create `Procfile` for Heroku/Render

Create `backend/Procfile`:
```
web: java -jar target/career-pathway-0.0.1-SNAPSHOT.jar
```

---

## 📱 Flutter App Configuration

### Option A: Use Settings Screen (Recommended)

1. Open app on your phone
2. Go to Settings → Backend Configuration
3. Enter your deployed backend URL
4. Test and save

### Option B: Hardcode Production URL (For Testing)

Update `frontend/lib/services/api_service.dart`:

```dart
static Future<String> get baseUrl async {
  if (kIsWeb) {
    return 'http://localhost:8080/api';
  } else {
    // Production URL
    const productionUrl = 'https://your-app.up.railway.app/api';
    const useProduction = true; // Set to true for production
    
    if (useProduction) {
      return productionUrl;
    }
    
    // Development: use smart detection
    try {
      final baseUrl = await SmartNetworkDetector.getBestBackendUrl();
      return baseUrl.endsWith('/api') ? baseUrl : '$baseUrl/api';
    } catch (e) {
      return 'http://10.0.2.2:8080/api';
    }
  }
}
```

---

## ✅ Testing Your Deployment

1. **Test Backend Health Endpoint**
   ```bash
   curl https://your-app.up.railway.app/api/public/health
   ```
   Should return: `{"status":"ok","message":"Backend is running"}`

2. **Test from Phone**
   - Open app
   - Go to Settings → Backend Configuration
   - Enter your backend URL
   - Click "Test Connection"
   - Should show "✅ Connection successful!"

3. **Test Login**
   - Try logging in with your credentials
   - Should work without local backend running

---

## 🐛 Troubleshooting

### Backend Not Accessible

1. **Check CORS Settings**
   - Make sure `cors.allowed-origins=*` in production (or set specific origins)
   - Update `WebSecurityConfig.java` if needed

2. **Check Database Connection**
   - Verify PostgreSQL is running on cloud service
   - Check environment variables are set correctly

3. **Check Logs**
   - Railway: Go to service → "Logs"
   - Render: Go to service → "Logs"
   - Look for errors

### App Can't Connect

1. **Verify URL Format**
   - Use `https://` (not `http://`) for production
   - Don't include `/api` in the base URL (app adds it automatically)
   - Example: `https://careerfit-backend.up.railway.app`

2. **Check Network**
   - Make sure phone has internet connection
   - Try accessing backend URL in phone's browser

3. **Check SSL Certificate**
   - Some cloud providers use self-signed certificates
   - You may need to configure HTTP client to accept them

---

## 💰 Cost Estimates

- **Railway**: Free tier (500 hours/month), then $5/month
- **Render**: Free tier available, then $7/month
- **Heroku**: $7/month (no free tier anymore)
- **AWS/GCP/Azure**: Pay-as-you-go, can be very cheap for small apps

---

## 🎉 You're Done!

Once deployed:
1. ✅ Backend runs 24/7 in the cloud
2. ✅ No need to run backend locally
3. ✅ App works on phone from anywhere
4. ✅ Database is managed by cloud provider

---

## 📞 Need Help?

- Railway Docs: https://docs.railway.app
- Render Docs: https://render.com/docs
- Spring Boot Deployment: https://spring.io/guides/gs/spring-boot-for-azure/

