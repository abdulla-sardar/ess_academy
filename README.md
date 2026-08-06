# 🦁 ESS Academy — Elegant Senior Students

A full-featured educational platform for 12th-grade students following the Arabic curriculum in the Kurdistan Region — built for the "Elegant Senior Students" learning community. Flutter + Firebase, with student, teacher, and admin roles.

## 📱 Screenshots

| Login | Home Dashboard | Leaderboard | Profile |
|:---:|:---:|:---:|:---:|
| ![Login](screenshots/login.png) | ![Home](screenshots/home_dashboard.png) | ![Leaderboard](screenshots/leaderboard.png) | ![Profile](screenshots/profile.png) |

## ✨ Features

- 🎓 **Student experience** — courses, lectures (video/PDF), quizzes, results, leaderboard, and private/secret classes
- 🔥 **Gamification system** — XP & levels, smart streaks (with freezes), adaptive daily goals, 30 badges, daily challenges, and AI-generated motivational messages
- 👨‍🏫 **Teacher dashboard** — course management, quiz builder, private class management
- 🛠️ **Admin dashboard** — manage teachers, exams, users, and content across the platform
- 🔍 **Global search** — find any course, lecture, or quiz from one search bar
- 🔐 **Authentication** — email/password and Google Sign-In via Firebase Auth
- 🌐 **Bilingual & themeable** — Arabic RTL interface with language/theme settings

## 🛠️ Tech Stack

- **Framework:** Flutter & Dart
- **Backend:** Firebase (Auth, Firestore, Storage, Cloud Functions, Cloud Messaging)
- **AI:** Daily motivational messages generated via a Firebase Cloud Function calling Claude (Anthropic), with keys held in Firebase Secret Manager — never in the client
- **State management:** Provider
- **Navigation:** go_router
- **Media:** chewie / video_player (lectures), flutter_pdfview (study materials)
- **UI:** fl_chart, lottie, shimmer, smooth_page_indicator

## 📁 Project Structure

```
lib/
├── core/                  # design system, shared constants (colors, subject styles, school data), utils, controllers
├── services/              # auth, firestore, storage, upload, notifications, updates, admin
└── features/
    ├── auth/              # login, signup, splash, profile completion, forgot password
    ├── student/            # home, subjects, courses, quizzes, results, leaderboard, private classes, settings
    ├── teacher/            # dashboard, courses, private classes, quiz builder
    ├── admin/              # dashboard (home/users/content/settings), teacher & exam & user management
    └── shared/             # widgets shared across roles

functions/                 # Firebase Cloud Functions
└── index.js                # AI motivational messages, transactional email (secured via Secret Manager)
```

## 🚀 Getting Started

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Add your own Firebase project config (`google-services.json` / `GoogleService-Info.plist` / `firebase_options.dart` via FlutterFire CLI)
3. Run the app:
   ```bash
   flutter run
   ```

### Cloud Functions (optional, for backend development)

```bash
cd functions
npm install
firebase functions:secrets:set ANTHROPIC_KEY
firebase functions:secrets:set SMTP_PASS
firebase deploy --only functions
```

## 👤 Author

**Abdullah Baban** — Informatics & Software Engineer
[LinkedIn](https://linkedin.com/in/abdullah-baban-9714b6424) · [GitHub](https://github.com/abdulla-sardar)
