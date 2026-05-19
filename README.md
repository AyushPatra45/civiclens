# CivicLens

AI-powered political transparency and news verification platform focused on Indian politics, fake news detection, and public awareness.

## 🚀 Features
- **AI News Verification**: Paste a headline or article, and our AI (powered by Gemini) will analyze it for credibility, bias, and reliability.
- **Politician Profiles**: Explore detailed profiles of elected representatives, including assets, criminal cases, parliamentary performance, and social media links.
- **Trending News**: Stay up-to-date with top political news verified by AI.
- **Admin Dashboard**: Manage politicians, news articles, and verification flags.
- **Bookmarks**: Save news articles and politicians for later viewing.
- **Dark/Light Mode**: Premium Material 3 design adapting to your system theme.

## 🛠 Tech Stack
- **Framework**: Flutter (Material 3)
- **State Management**: Riverpod (`flutter_riverpod`, `riverpod_annotation`)
- **Backend (BaaS)**: Firebase (Authentication, Firestore, Storage)
- **AI Engine**: Google Gemini API
- **News API**: NewsAPI.org
- **Architecture**: Clean Architecture (Presentation, Domain/Data, Services)

## 📦 Setup & Installation

### Prerequisites
- Flutter SDK 3.x
- Firebase CLI installed (`npm install -g firebase-tools`)
- FlutterFire CLI installed (`dart pub global activate flutterfire_cli`)

### 1. Environment Variables
Create a `.env` file in the root of the project and add your API keys:
```env
# Gemini AI API Key (Get it from https://aistudio.google.com/apikey)
GEMINI_API_KEY=your_gemini_api_key_here

# NewsAPI Key (Get it from https://newsapi.org)
NEWS_API_KEY=your_news_api_key_here
```

### 2. Firebase Configuration
This project uses Firebase for Authentication and Firestore. Follow these steps to link your Firebase project:

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication** (Email/Password) in the Firebase Console.
3. Enable **Firestore Database** in test mode or with appropriate security rules.
4. Run the FlutterFire configuration tool from the root of this project:
   ```bash
   flutterfire configure
   ```
5. Select your Firebase project and the platforms you want to support (Android, iOS, Web).
6. The CLI will generate `lib/firebase_options.dart`.
7. Open `lib/main.dart` and uncomment the Firebase initialization code:
   ```dart
   import 'firebase_options.dart';

   // ... inside main() ...
   await Firebase.initializeApp(
     options: DefaultFirebaseOptions.currentPlatform,
   );
   ```

### 3. Build & Run
Get the dependencies and run the app:
```bash
flutter pub get
flutter run
```

## 📂 Project Structure

```
lib/
├── app.dart                   # Root app widget (Theme, Routing)
├── main.dart                  # Entry point
├── core/                      # Core features
│   ├── constants/             # App, API constants
│   ├── routes/                # Navigation router
│   ├── theme/                 # App Colors & Theme (Light/Dark)
│   ├── utils/                 # Helpers and Validators
│   └── widgets/               # Reusable UI components
├── features/                  # Feature modules
│   ├── admin/                 # Admin dashboard and management
│   ├── auth/                  # Login, Signup, Profile
│   ├── bookmarks/             # Saved items
│   ├── home/                  # Feed, Trending News
│   ├── news_detail/           # Article full view
│   ├── politicians/           # Leader profiles and search
│   ├── search/                # Unified search
│   └── verification/          # AI Fact-checker
├── navigation/                # Bottom Navigation wrapper
└── services/                  # External services (Firebase, Gemini, NewsAPI)
```

## 🏆 Use Cases
- **Hackathons**: Easy to setup, visually stunning, solves a real-world problem.
- **Portfolio**: Demonstrates state management (Riverpod), clean architecture, third-party API integration, AI utilization, and complex UI layouts.
- **Real-world Deployment**: Scalable structure with Firebase integration, ready for production use.
