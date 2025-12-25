# Career Pathway - AI-Powered Career Recommendation System

A modern mobile application that helps students and professionals discover career paths that match their skills, interests, and goals using AI-powered recommendations.

## 🚀 Features

### 🟢 Core Features
- **Smart Questionnaire**: Interactive 10-question assessment with progress tracking
- **AI-Powered Recommendations**: Gemini AI integration for personalized career suggestions
- **Personal Dashboard**: Save and track multiple career paths
- **Detailed Roadmaps**: Step-by-step learning paths from beginner to expert
- **Modern UI**: Beautiful, responsive design with animations

### 🟩 Advanced Features
- **JWT Authentication**: Secure user authentication and session management
- **Progress Tracking**: Visual progress indicators for each career path
- **Bookmark System**: Save favorite careers and resources
- **Social Login**: Google and GitHub integration (demo ready)
- **Dark/Light Mode**: Theme switching capability
- **Responsive Design**: Works on mobile, tablet, and web

## 🏗️ Technology Stack

### Backend
- **Java Spring Boot 3.2.0**: RESTful API development
- **PostgreSQL**: Production-ready database
- **JWT Authentication**: Secure token-based authentication
- **Gemini AI API**: AI-powered career recommendations
- **JPA/Hibernate**: Object-relational mapping
- **Maven**: Dependency management

### Frontend
- **Flutter**: Cross-platform mobile development
- **Provider**: State management
- **Go Router**: Navigation and routing
- **HTTP/Dio**: API communication
- **Shared Preferences**: Local storage
- **Flutter Animate**: Smooth animations

## 📱 App Flow

1. **Welcome & Login**: Splash screen with modern authentication
2. **Smart Questionnaire**: Interactive assessment with 10 questions
3. **AI Recommendations**: Personalized career suggestions
4. **Dashboard**: Personal career tracking hub
5. **Career Details**: Detailed roadmaps and learning resources

## 🛠️ Setup Instructions

### Prerequisites
- Java 17+
- Flutter 3.0+
- PostgreSQL 12+
- Maven 3.6+
- Android Studio / VS Code

### Backend Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd careerfit/backend
   ```

2. **Configure Database**
   ```bash
   # Create PostgreSQL database
   createdb careerpathway
   ```

3. **Update Configuration**
   ```properties
   # backend/src/main/resources/application.properties
   spring.datasource.url=jdbc:postgresql://localhost:5432/careerpathway
   spring.datasource.username=your_username
   spring.datasource.password=your_password
   gemini.api.key=your_gemini_api_key
   ```

4. **Run the Application**
   ```bash
   mvn spring-boot:run
   ```

### Frontend Setup

1. **Navigate to frontend directory**
   ```bash
   cd ../frontend
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the Application**
   ```bash
   flutter run
   ```

## 🔧 Configuration

### Environment Variables
```bash
# Backend
GEMINI_API_KEY=GEMINI_API_KEY
DB_PASSWORD=postgres

# Frontend
API_BASE_URL=http://localhost:8080/api
```

### API Endpoints

#### Authentication
- `POST /api/auth/signin` - User login
- `POST /api/auth/signup` - User registration
- `GET /api/auth/me` - Get current user

#### Questionnaire
- `POST /api/questionnaire/submit` - Submit questionnaire
- `GET /api/questionnaire/recommendations` - Get AI recommendations

#### Dashboard
- `GET /api/dashboard/careers` - Get user careers
- `POST /api/dashboard/careers/{id}` - Add career to dashboard
- `DELETE /api/dashboard/careers/{id}` - Remove career from dashboard

## 📊 Database Schema

### Tables
- **users**: User accounts and profiles
- **questionnaires**: User assessment responses
- **careers**: Career information and details
- **user_careers**: User-career relationships and progress

## 🎨 UI Components

### Screens
- **SplashScreen**: Animated welcome screen
- **LoginScreen**: Modern authentication UI
- **SignupScreen**: User registration form
- **QuestionnaireScreen**: Interactive assessment
- **RecommendationsScreen**: AI-powered career cards
- **DashboardScreen**: Personal career hub
- **CareerDetailScreen**: Detailed roadmap view

### Widgets
- **Animated Cards**: Smooth transitions and effects
- **Progress Indicators**: Visual progress tracking
- **Interactive Forms**: Dynamic questionnaire
- **Timeline Widget**: Roadmap visualization

## 🤖 AI Integration

### Gemini API Integration
The app uses Google's Gemini AI to analyze user responses and provide personalized career recommendations:

```java
// Backend AI Service
@Service
public class AiRecommendationService {
    public List<CareerRecommendationResponse> getCareerRecommendations(String questionnaireAnswers) {
        // Send user answers to Gemini API
        // Parse AI response
        // Return structured career recommendations
    }
}
```

### AI Prompt Structure
```
Based on the following user questionnaire answers, recommend 5-6 career paths...
User Answers: {questionnaire_answers}

Please respond with a JSON array of career objects with:
- title, description, category
- average salary, demand score
- required skills, learning resources
- roadmap steps with difficulty levels
```

## 🚀 Deployment

### 📱 Deploy Online (Use App on Phone Without Local Backend)

**Want to use your app on your phone without running the backend locally?** 

👉 **See [QUICK_DEPLOYMENT.md](QUICK_DEPLOYMENT.md) for a 5-minute setup guide!**

👉 **See [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) for detailed deployment instructions.**

**Quick Summary:**
1. Deploy backend to Railway/Render/Heroku (free tiers available)
2. Configure app on phone with the deployed backend URL
3. Done! App works from anywhere without local backend

### Backend Deployment
1. **Build JAR file**
   ```bash
   mvn clean package
   ```

2. **Deploy to cloud**
   ```bash
   java -jar target/career-pathway-0.0.1-SNAPSHOT.jar
   ```

### Frontend Deployment
1. **Build APK**
   ```bash
   flutter build apk --release
   ```

2. **Build Web**
   ```bash
   flutter build web --release
   ```

## 📈 Future Enhancements

### Planned Features
- **AI Chatbot**: Career guidance assistant
- **Analytics Dashboard**: Career trend insights
- **Social Features**: Share progress with peers
- **Mentorship Matching**: Connect with industry professionals
- **Job Board Integration**: Real job opportunities
- **Skill Assessment**: Technical skill testing

### Technical Improvements
- **Caching**: Redis for better performance
- **Microservices**: Break down monolithic backend
- **Real-time Updates**: WebSocket integration
- **Offline Support**: Local data synchronization
- **Push Notifications**: Career milestone alerts

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- **Google Gemini AI** for career recommendation engine
- **Flutter Team** for the amazing framework
- **Spring Boot Community** for robust backend tools
- **Open Source Contributors** for various packages used

## 📞 Support

For support and questions:
- Create an issue in the repository
- Contact: [your-email@example.com]
- Documentation: [project-docs-url]

---

**Built with ❤️ for career development and growth**

