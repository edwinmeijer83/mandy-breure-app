# Dietitian Mandy Breure App

A complete mobile application for dietitian clients to discover healthy recipes and learn to cook without processed food.

## Quick Start Guide

### Prerequisites
1. Install Flutter: https://docs.flutter.dev/get-started/install
2. Create a Supabase account: https://supabase.com

### Setup Steps

#### 1. Install Flutter
```bash
# macOS
brew install flutter

# Or download from: https://docs.flutter.dev/get-started/install
```

#### 2. Set Up Supabase Backend

1. Go to https://supabase.com and create a new project
2. Wait for the database to be ready (2-3 minutes)
3. Go to SQL Editor and run the entire `supabase/schema.sql` file
4. Go to Authentication > Providers and enable:
   - Email
   - Google (add OAuth credentials)
   - Apple (add OAuth credentials)
5. Go to Storage and create two buckets:
   - `recipes` (public)
   - `articles` (public)

#### 3. Configure the App

Copy your Supabase credentials:
```bash
# In lib/core/config/supabase_config.dart, add:
# - Your Supabase URL
# - Your Supabase Anon Key
```

#### 4. Install Dependencies
```bash
flutter pub get
```

#### 5. Run the App
```bash
# iOS Simulator
flutter run -d ios

# Android Emulator
flutter run -d android

# Chrome (for testing)
flutter run -d chrome
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # Main app configuration
├── core/
│   ├── config/              # Supabase config
│   ├── theme/               # App theme
│   └── services/            # Backend services
├── models/                  # Data models
├── providers/               # State management (Riverpod)
├── screens/                 # UI screens
└── widgets/                 # Reusable components
```

## Admin Panel

Open `admin-panel/index.html` in your browser to manage recipes and articles.

## Features Included

✅ Email/Password/Google/Apple authentication
✅ Recipe browsing with search and filters
✅ Portion scaling
✅ Similar recipes algorithm
✅ Article/education section
✅ User allergen preferences
✅ Admin panel for content management

## Tech Stack

- **Frontend**: Flutter 3.x
- **Backend**: Supabase (PostgreSQL)
- **State Management**: Riverpod
- **Storage**: Supabase Storage
- **Auth**: Supabase Auth

## Next Steps

1. Add your logo to `assets/images/logo.png`
2. Customize colors in `lib/core/theme/app_theme.dart`
3. Add real recipe content via admin panel
4. Test on physical devices
5. Deploy to App Store / Play Store

## Support

For issues, contact: your-email@example.com
