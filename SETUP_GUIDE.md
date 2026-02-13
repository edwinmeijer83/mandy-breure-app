# 🚀 COMPLETE SETUP GUIDE
## Dietitian Mandy Breure App

This guide will take you from zero to a fully working app in about 30 minutes.

---

## 📋 STEP 1: INSTALL FLUTTER (15 minutes)

### macOS:
```bash
# Install Homebrew if you don't have it
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Flutter
brew install --cask flutter

# Verify installation
flutter doctor
```

### Windows:
1. Download Flutter SDK: https://docs.flutter.dev/get-started/install/windows
2. Extract to `C:\src\flutter`
3. Add to PATH: `C:\src\flutter\bin`
4. Run `flutter doctor` in Command Prompt

### Linux:
```bash
# Download Flutter
cd ~/
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.0-stable.tar.xz
tar xf flutter_linux_3.16.0-stable.tar.xz

# Add to PATH
echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.bashrc
source ~/.bashrc

# Verify
flutter doctor
```

---

## 📋 STEP 2: CREATE SUPABASE PROJECT (10 minutes)

### 2.1 Sign Up for Supabase
1. Go to https://supabase.com
2. Click "Start your project"
3. Sign up with GitHub (easiest)

### 2.2 Create New Project
1. Click "New Project"
2. Choose an organization name (or create one)
3. Project details:
   - **Name**: `mandy-breure-app`
   - **Database Password**: Choose a strong password (save it!)
   - **Region**: Choose closest to Netherlands (e.g., West EU)
4. Click "Create new project"
5. **Wait 2-3 minutes** for database to initialize

### 2.3 Run Database Schema
1. Once project is ready, go to **SQL Editor** (left sidebar)
2. Click "+ New query"
3. Copy the ENTIRE contents of `supabase/schema.sql`
4. Paste into the editor
5. Click "Run" (or press Cmd/Ctrl + Enter)
6. You should see: ✅ Success. No rows returned

### 2.4 Create Storage Buckets
1. Go to **Storage** (left sidebar)
2. Click "Create a new bucket"
3. Name: `recipes`, Public bucket: ✅ ON
4. Click "Create bucket"
5. Repeat for `articles` bucket

### 2.5 Enable Authentication Providers
1. Go to **Authentication** → **Providers** (left sidebar)
2. **Email** should already be enabled
3. Click on **Google**:
   - Enable it
   - You'll need Google OAuth credentials (see below)
4. Click on **Apple**:
   - Enable it
   - You'll need Apple Sign-In credentials (see below)

**Google OAuth Setup** (Optional for MVP):
1. Go to https://console.cloud.google.com
2. Create a new project
3. Enable Google+ API
4. Create OAuth 2.0 credentials
5. Copy Client ID and Secret to Supabase

**Apple Sign-In Setup** (Optional for MVP):
1. Go to https://developer.apple.com
2. Register an App ID
3. Enable Sign in with Apple
4. Create a Service ID
5. Copy credentials to Supabase

*Note: For MVP testing, you can skip Google/Apple and just use email login.*

### 2.6 Get Your Credentials
1. Go to **Project Settings** → **API** (left sidebar)
2. Copy these two values:
   - **Project URL** (looks like: `https://xxxxx.supabase.co`)
   - **anon public** key (long string under "Project API keys")

---

## 📋 STEP 3: CONFIGURE THE APP (2 minutes)

### 3.1 Add Supabase Credentials to Flutter App
1. Open `lib/core/config/supabase_config.dart`
2. Replace the placeholder values:
```dart
static const String supabaseUrl = 'https://YOUR-PROJECT-ID.supabase.co'; // ← Paste here
static const String supabaseAnonKey = 'YOUR-ANON-KEY-HERE'; // ← Paste here
```

### 3.2 Add Credentials to Admin Panel
1. Open `admin-panel/index.html`
2. Find line ~270 and replace:
```javascript
const SUPABASE_URL = 'https://YOUR-PROJECT-ID.supabase.co'; // ← Paste here
const SUPABASE_ANON_KEY = 'YOUR-ANON-KEY-HERE'; // ← Paste here
```

---

## 📋 STEP 4: RUN THE APP (5 minutes)

### 4.1 Install Dependencies
```bash
cd mandy-breure-app
flutter pub get
```

### 4.2 Run on Simulator/Emulator

**iOS Simulator (Mac only):**
```bash
# Open Xcode if not already open
open -a Simulator

# Run app
flutter run
```

**Android Emulator:**
```bash
# Open Android Studio, create/start emulator from AVD Manager
# Then run:
flutter run
```

**Chrome (for quick testing):**
```bash
flutter run -d chrome
```

### 4.3 Create Test Account
Since you don't have any users yet:

1. When app opens to login screen
2. You need to create an admin account in Supabase:
   - Go to Supabase Dashboard → **Authentication** → **Users**
   - Click "Add user"
   - Email: `admin@example.com`
   - Password: `test123456`
   - Click "Create user"
   
3. Set user as admin:
   - Go to **SQL Editor**
   - Run this query:
   ```sql
   INSERT INTO profiles (id, role)
   SELECT id, 'admin' FROM auth.users 
   WHERE email = 'admin@example.com';
   ```

4. Now log in with: `admin@example.com` / `test123456`

---

## 📋 STEP 5: ADD YOUR FIRST RECIPE (5 minutes)

### 5.1 Open Admin Panel
```bash
# Open admin panel in browser
cd admin-panel
# Double-click index.html OR
python3 -m http.server 8000
# Then go to: http://localhost:8000
```

### 5.2 Log In
- Email: `admin@example.com`
- Password: `test123456`

### 5.3 Create Recipe
1. Click "Recepten" tab
2. Click "+ Nieuw Recept"
3. Fill in:
   - **Titel**: Quinoa Salade
   - **Type**: Lunch
   - **Bereidingstijd**: 25
   - **Complexiteit**: ⭐⭐
   - **Calorieën**: 420
   - **Porties**: 4
   - **Intro**: Een gezonde lunch vol eiwitten
   - **Ingrediënten**:
     ```
     200 g Quinoa
     1 stuks Avocado
     150 g Cherry tomaten
     2 el Olijfolie
     ```
   - **Stappen**:
     ```
     Kook de quinoa volgens verpakking
     Snijd de avocado en tomaten
     Meng alles met olijfolie
     ```
   - **Status**: Gepubliceerd
4. Click "Opslaan"

### 5.4 View in App
1. Go back to your running Flutter app
2. Pull down to refresh
3. You should see your recipe! 🎉

---

## 🎯 WHAT YOU NOW HAVE

✅ Working Flutter app on iOS/Android
✅ User authentication (email login)
✅ Recipe browsing and filtering
✅ Recipe detail with portion scaling
✅ Admin panel to add/manage recipes
✅ Database with sample data
✅ Ready for real content

---

## 📱 NEXT STEPS

### 1. Add Real Recipes
Use the admin panel to add your actual recipes with real photos.

To add photos:
1. Go to Supabase Dashboard → **Storage** → `recipes`
2. Click "Upload file"
3. Upload image
4. Right-click uploaded image → "Copy URL"
5. Use this URL in admin panel (coming soon feature) or database

### 2. Customize Branding
Edit `lib/core/theme/app_theme.dart`:
```dart
static const Color primaryGreen = Color(0xFF6B9080); // Your color
```

### 3. Add Your Logo
1. Create a logo image (PNG, 1024x1024)
2. Save as `assets/images/logo.png`
3. Update login screen to use it

### 4. Test All Features
- Create different recipe types
- Test filters
- Test search
- Test portion scaling
- Test similar recipes

### 5. Deploy to App Stores

**iOS (TestFlight):**
```bash
flutter build ios
# Open ios/Runner.xcworkspace in Xcode
# Archive → Distribute to App Store Connect
```

**Android (Google Play):**
```bash
flutter build appbundle
# Upload to Google Play Console
```

---

## 🐛 TROUBLESHOOTING

### "Flutter not found"
- Verify Flutter is in PATH: `echo $PATH`
- Re-run: `flutter doctor`

### "Supabase connection failed"
- Check credentials in `supabase_config.dart`
- Verify Supabase project is running
- Check internet connection

### "No recipes showing"
- Pull down to refresh
- Check recipe status is "published"
- Check SQL query ran successfully
- Look at browser console in admin panel for errors

### "Build failed"
- Run: `flutter clean && flutter pub get`
- Check Xcode/Android Studio are installed
- Update Flutter: `flutter upgrade`

### "Can't log in"
- Verify user exists in Supabase → Authentication → Users
- Check user has profile with role: `SELECT * FROM profiles;`
- Try password reset

---

## 📞 NEED HELP?

Common issues and solutions:

**App crashes on startup:**
- Check supabase_config.dart has correct credentials
- Run: `flutter clean && flutter pub get && flutter run`

**White screen after login:**
- Check database schema ran successfully
- Verify RLS policies are enabled
- Check browser console for errors

**Recipes not loading:**
- Add at least one published recipe
- Check filters aren't excluding everything
- Verify Supabase connection in debug logs

---

## 🎉 YOU'RE DONE!

You now have a fully functional recipe app with:
- Mobile app (iOS/Android)
- Admin panel
- Database
- Authentication
- All core features

Time to add your content and customize the design! 🚀

---

## 📚 USEFUL RESOURCES

- Flutter docs: https://docs.flutter.dev
- Supabase docs: https://supabase.com/docs
- App specification: See main README.md
- This project on GitHub: [coming soon]

**Happy cooking!** 👨‍🍳👩‍🍳
