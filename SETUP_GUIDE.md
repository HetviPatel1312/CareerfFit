# CareerFit Setup Guide

This guide will help you set up the CareerFit Career Pathway System on your local machine.

## Prerequisites

Before starting, ensure you have the following installed:

- **Java 17+** - [Download here](https://adoptium.net/)
- **PostgreSQL 13+** - [Download here](https://www.postgresql.org/download/)
- **Flutter SDK 3.0+** - [Download here](https://flutter.dev/docs/get-started/install)
- **Git** - [Download here](https://git-scm.com/downloads)
- **IDE** - Android Studio, VS Code, or IntelliJ IDEA

## Backend Setup (Spring Boot)

### 1. Database Setup

1. **Install PostgreSQL** and start the service
2. **Create the database**:
   ```bash
   # Connect to PostgreSQL as superuser
   psql -U postgres
   
   # Run the setup script
   \i backend/database_setup.sql
   ```

3. **Verify database creation**:
   ```bash
   psql -U careerfit_user -d careerfit -c "\dt"
   ```

### 2. Gemini API Setup

1. **Get Gemini API Key**:
   - Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
   - Create a new API key
   - Copy the API key

2. **Set Environment Variable**:
   ```bash
   # Windows (PowerShell)
   $env:GEMINI_API_KEY="your-gemini-api-key-here"
   
   # Linux/Mac
   export GEMINI_API_KEY="your-gemini-api-key-here"
   ```

### 3. Run Backend

```bash
cd backend
./mvnw spring-boot:run
```

The backend will start on `http://localhost:8080`

## Frontend Setup (Flutter)

### 1. Install Dependencies

```bash
cd frontend
flutter pub get
```

### 2. Run Flutter App

```bash
# For Android
flutter run

# For iOS (Mac only)
flutter run -d ios

# For Web
flutter run -d web
```

## Project Structure

```
careerfit/
├── backend/                 # Spring Boot API
│   ├── src/main/java/com/careerfit/
│   │   ├── controller/      # REST Controllers
│   │   ├── service/         # Business Logic
│   │   ├── repository/      # Data Access
│   │   ├── model/           # Entity Models
│   │   ├── dto/             # Data Transfer Objects
│   │   └── security/         # JWT Security
│   ├── src/main/resources/
│   │   └── application.yml  # Configuration
│   └── pom.xml              # Maven Dependencies
├── frontend/                # Flutter App
│   ├── lib/
│   │   ├── screens/         # UI Screens
│   │   ├── widgets/         # Reusable Components
│   │   ├── providers/       # State Management
│   │   ├── models/          # Data Models
│   │   ├── services/        # API Services
│   │   └── utils/           # Utilities
│   └── pubspec.yaml         # Flutter Dependencies
└── docs/                    # Documentation
```

## API Endpoints

### Authentication
- `POST /api/auth/signin` - User login
- `POST /api/auth/signup` - User registration

### Recommendations
- `POST /api/recommendations/generate` - Generate AI career recommendations

### Questionnaires
- `GET /api/questionnaires` - Get all questions
- `POST /api/questionnaires/responses` - Submit responses

### Careers
- `GET /api/careers` - Get all careers
- `GET /api/careers/{id}` - Get career details
- `POST /api/careers/save` - Save career to dashboard

## Configuration

### Backend Configuration (`application.yml`)

```yaml
# Database
spring.datasource.url=jdbc:postgresql://localhost:5432/careerfit
spring.datasource.username=careerfit_user
spring.datasource.password=careerfit_pass

# JWT
jwt.secret=your-secret-key-here
jwt.expiration=86400000

# Gemini API
gemini.api.key=${GEMINI_API_KEY}
gemini.api.url=https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent
```

### Frontend Configuration

Update the API base URL in `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'http://localhost:8080/api';
```

## Testing the Application

1. **Start Backend**: `cd backend && ./mvnw spring-boot:run`
2. **Start Frontend**: `cd frontend && flutter run`
3. **Register Account**: Create a new user account
4. **Complete Questionnaire**: Answer the 10 questions
5. **View Recommendations**: See AI-generated career suggestions
6. **Explore Dashboard**: Save careers and track progress

## Troubleshooting

### Common Issues

1. **Database Connection Error**:
   - Ensure PostgreSQL is running
   - Check database credentials in `application.yml`
   - Verify database exists: `psql -U careerfit_user -d careerfit`

2. **Gemini API Error**:
   - Verify API key is set correctly
   - Check API quota and billing
   - Ensure network connectivity

3. **Flutter Build Error**:
   - Run `flutter clean && flutter pub get`
   - Check Flutter version compatibility
   - Update dependencies if needed

4. **CORS Issues**:
   - Backend CORS is configured for `localhost:3000` and `localhost:8080`
   - Update CORS settings if using different ports

### Logs

- **Backend Logs**: Check console output for Spring Boot logs
- **Frontend Logs**: Use `flutter logs` or IDE debug console
- **Database Logs**: Check PostgreSQL logs in installation directory

## Development Tips

1. **Hot Reload**: Flutter supports hot reload for quick UI changes
2. **API Testing**: Use Postman or curl to test backend endpoints
3. **Database Management**: Use pgAdmin or similar tools for database management
4. **Debugging**: Use IDE debuggers for both Flutter and Spring Boot

## Next Steps

1. **Customize Questions**: Modify questionnaire in database
2. **Add More Careers**: Insert additional career data
3. **Enhance UI**: Customize Flutter UI components
4. **Deploy**: Set up production deployment

## Support

For issues and questions:
1. Check the troubleshooting section above
2. Review logs for error messages
3. Ensure all prerequisites are installed correctly
4. Verify configuration settings
