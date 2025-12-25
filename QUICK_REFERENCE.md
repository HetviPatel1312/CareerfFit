# CareerFit - Quick Reference Card
## For Viva Presentation

---

## 🎯 **ONE-LINER**
AI-powered mobile app that recommends personalized career paths based on user questionnaire responses using Google Gemini AI.

---

## 🏗️ **TECH STACK**

**Frontend:** Flutter (Android/iOS/Web)  
**Backend:** Spring Boot 3.2.0 (Java 17)  
**Database:** PostgreSQL  
**AI:** Google Gemini 2.5 Flash API  
**Auth:** JWT (JSON Web Tokens)  
**State:** Provider Pattern  

---

## 🔄 **MAIN WORKFLOW**

1. **User Registration/Login** → JWT token generated
2. **10-Question Questionnaire** → Answers saved to DB
3. **AI Processing** → Gemini AI analyzes answers
4. **Recommendations** → 5-6 careers with match scores
5. **Dashboard** → User tracks career progress
6. **Career Details** → Roadmap, skills, resources

---

## 🗄️ **DATABASE TABLES**

1. **users** - User accounts (email, password, role)
2. **questionnaires** - User assessment answers
3. **careers** - Career information (title, skills, roadmap)
4. **user_careers** - Links users to careers (progress, bookmarks)

---

## 🔑 **KEY API ENDPOINTS**

**Auth:**
- `POST /api/auth/signup` - Register
- `POST /api/auth/signin` - Login
- `GET /api/auth/me` - Current user

**Questionnaire:**
- `POST /api/questionnaire/submit` - Submit answers
- `GET /api/questionnaire/recommendations` - Get recommendations

**Dashboard:**
- `GET /api/dashboard/careers` - User's careers
- `GET /api/careers/{id}` - Career details

**Admin:**
- `GET /api/admin/stats` - Statistics
- `GET /api/admin/users` - User management
- `POST /api/admin/careers` - Add career

---

## 🤖 **AI INTEGRATION**

**Service:** `AiRecommendationService`  
**API:** Google Gemini 2.5 Flash  
**Process:** 
1. Build prompt from user answers
2. Call Gemini API
3. Parse JSON response
4. Save to database
5. Fallback if AI fails

**Output:** 5-6 careers with:
- Title, description, category
- Salary, demand score
- Required skills
- Learning resources
- Roadmap steps
- Match score (0-100)

---

## 🔐 **SECURITY**

- **JWT Tokens:** 7-day expiration
- **Password Hashing:** BCrypt
- **Role-Based Access:** USER vs ADMIN
- **CORS:** Configured for mobile
- **Input Validation:** Jakarta Validation

---

## 📱 **KEY FEATURES**

✅ Smart Network Auto-Detection (finds backend automatically)  
✅ AI-Powered Recommendations (Gemini AI)  
✅ Progress Tracking (roadmap steps)  
✅ Bookmark System (save favorites)  
✅ Admin Panel (user & career management)  
✅ Cross-Platform (Android/iOS/Web)  
✅ Dark/Light Mode  
✅ Offline Support  

---

## 🎨 **UI/UX**

- Material Design 3
- Smooth animations (Flutter Animate)
- Premium design system
- Responsive layouts
- Progress indicators
- Loading states

---

## 🚀 **SETUP QUICK STEPS**

**Backend:**
1. PostgreSQL database: `careerfit`
2. Set `GEMINI_API_KEY` environment variable
3. `mvn spring-boot:run`
4. Runs on `http://localhost:8080`

**Frontend:**
1. `flutter pub get`
2. `flutter run`
3. Auto-detects backend URL

---

## 💡 **INNOVATION POINTS**

1. **Smart Network Detection** - Solves mobile dev connectivity
2. **AI Fallback** - App works even if AI fails
3. **Progress Visualization** - Interactive roadmap
4. **Role-Based UI** - Separate user/admin experiences

---

## 📊 **ADMIN FEATURES**

- Dashboard statistics
- User management (view/delete)
- Career management (CRUD)
- Analytics and charts
- System monitoring

---

## 🎤 **DEMO FLOW** (10-15 min)

1. Launch app → Splash screen
2. Register new user
3. Complete questionnaire (10 questions)
4. Show AI recommendations
5. View dashboard with careers
6. Open career details (roadmap)
7. Show admin panel (if time)

---

## ❓ **COMMON QUESTIONS**

**Q: Why Flutter?**  
A: Cross-platform, single codebase, native performance

**Q: How does AI work?**  
A: User answers → Gemini API → Parsed JSON → Saved to DB

**Q: Network issues?**  
A: Smart detector scans IPs, caches working URLs

**Q: Security?**  
A: JWT tokens, BCrypt passwords, role-based access

**Q: Scalability?**  
A: RESTful API, stateless auth, PostgreSQL, modular services

---

## 📁 **PROJECT STRUCTURE**

```
backend/
  ├── controller/  # API endpoints
  ├── service/    # Business logic
  ├── repository/ # Data access
  └── model/      # Entities

frontend/
  ├── screens/    # UI pages
  ├── providers/  # State management
  ├── services/   # API calls
  └── utils/      # Utilities
```

---

## 🔧 **TROUBLESHOOTING**

**Backend not connecting:**
- Check PostgreSQL running
- Verify `GEMINI_API_KEY` set
- Check port 8080 available

**Frontend can't find backend:**
- Use manual config in settings
- Check same WiFi network
- Verify backend on `0.0.0.0:8080`

**AI not working:**
- Check API key valid
- Fallback recommendations will show
- Check logs in `gemini_response.json`

---

**Good luck! 🎉**

