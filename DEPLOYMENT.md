# 📱 DEPLOYMENT GUIDE
## Publishing to App Store & Google Play

---

## 🍎 iOS DEPLOYMENT (App Store)

### Prerequisites
- Mac computer with Xcode installed
- Apple Developer Account ($99/year)
- App built and tested on simulator

### Step 1: Configure App in Xcode

```bash
cd mandy-breure-app
open ios/Runner.xcworkspace
```

In Xcode:
1. Select **Runner** in left sidebar
2. Go to **Signing & Capabilities**
3. Select your **Team** (Apple Developer account)
4. Set **Bundle Identifier**: `com.mandybreure.app`
5. Enable **Automatically manage signing**

### Step 2: Configure App Icons

1. Create app icons (1024x1024 PNG):
   - Use https://appicon.co to generate all sizes
2. In Xcode: **Runner** → **Assets.xcassets** → **AppIcon**
3. Drag and drop each size

### Step 3: Configure Launch Screen

1. In Xcode: **Runner** → **LaunchScreen.storyboard**
2. Add your logo/branding
3. Set background color

### Step 4: Update Info.plist

File: `ios/Runner/Info.plist`

Add permissions (if using camera/location later):
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to save recipe photos</string>
<key>NSCameraUsageDescription</key>
<string>Take photos of your cooking</string>
```

### Step 5: Build for Release

```bash
flutter build ios --release
```

### Step 6: Archive in Xcode

1. In Xcode menu: **Product** → **Archive**
2. Wait for build to complete
3. When done, **Organizer** window opens
4. Select your archive
5. Click **Distribute App**
6. Choose **App Store Connect**
7. Follow prompts to upload

### Step 7: App Store Connect

1. Go to https://appstoreconnect.apple.com
2. Click **My Apps** → **+** → **New App**
3. Fill in details:
   - **Name**: Dietitian Mandy Breure
   - **Primary Language**: Dutch
   - **Bundle ID**: com.mandybreure.app
   - **SKU**: mandybreure001
4. Create app
5. Go to **App Information**:
   - Add description (Dutch)
   - Add keywords
   - Add screenshots (6.5" iPhone, 12.9" iPad)
   - Add preview video (optional)
6. Submit for review

**Approval time**: Usually 1-3 days

---

## 🤖 ANDROID DEPLOYMENT (Google Play)

### Prerequisites
- Android Studio installed
- Google Play Console account ($25 one-time)
- App built and tested on emulator

### Step 1: Create Keystore

```bash
cd mandy-breure-app/android/app

keytool -genkey -v -keystore mandy-breure-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias mandybreure

# Follow prompts to set password
# SAVE THIS PASSWORD - you'll need it!
```

### Step 2: Configure Signing

Create file: `android/key.properties`
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=mandybreure
storeFile=mandy-breure-key.jks
```

**⚠️ IMPORTANT**: Add to `.gitignore`:
```
android/key.properties
android/app/*.jks
```

Update `android/app/build.gradle`:

```gradle
// Add before android {}
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    // ... existing code ...
    
    // Add this:
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile file(keystoreProperties['storeFile'])
            storePassword keystoreProperties['storePassword']
        }
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
            // ... rest of release config
        }
    }
}
```

### Step 3: Update App Details

File: `android/app/src/main/AndroidManifest.xml`

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.mandybreure.app">
    
    <application
        android:label="Mandy Breure"
        android:icon="@mipmap/ic_launcher">
```

Update `android/app/build.gradle`:
```gradle
defaultConfig {
    applicationId "com.mandybreure.app"
    minSdkVersion 21
    targetSdkVersion 33
    versionCode 1
    versionName "1.0.0"
}
```

### Step 4: Create App Icons

1. Create icon (512x512 PNG)
2. Use https://romannurik.github.io/AndroidAssetStudio/
3. Generate adaptive icons
4. Replace in `android/app/src/main/res/`

### Step 5: Build App Bundle

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### Step 6: Google Play Console

1. Go to https://play.google.com/console
2. Click **Create app**
3. Fill in details:
   - **App name**: Dietitian Mandy Breure
   - **Default language**: Dutch (Nederlands)
   - **App or game**: App
   - **Free or paid**: Free
4. Complete all setup steps:
   - **App access**: All functionality available without restrictions
   - **Ads**: No ads
   - **Content rating**: Fill questionnaire
   - **Target audience**: 18+
   - **Privacy policy**: Add URL
5. Go to **Production** → **Create new release**
6. Upload `app-release.aab`
7. Add release notes (Dutch)
8. Review and rollout

**Approval time**: Usually a few hours to 1 day

---

## 📝 METADATA TEMPLATES

### App Description (Dutch)

**Short description (80 chars):**
```
Gezonde recepten zonder pakjes van diëtist Mandy Breure
```

**Full description:**
```
Ontdek heerlijke, gezonde recepten zonder pakjes en zakjes, speciaal samengesteld door diëtist Mandy Breure.

✨ FUNCTIES
• 100+ gezonde recepten
• Zoek op ingrediënten
• Filter op allergenen
• Pas porties aan
• Bereken calorieën
• Email boodschappenlijst
• Ontbijt, lunch, diner en snacks

🥗 KOKEN ZONDER PAKJES
Leer koken met verse ingrediënten en ontdek hoe lekker gezond eten kan zijn. Alle recepten zijn goedgekeurd door een professionele diëtist.

📚 EDUCATIE
Lees artikelen over gezonde voeding, meal prep tips en voorraad management.

Perfect voor:
- Gezonde levensstijl
- Gewichtsbeheer
- Specifieke dieetwensen
- Allergieën en intoleranties

Download nu en start met gezonder eten!
```

### Keywords (Comma-separated)
```
diëtist, recepten, gezond, koken, voeding, allergenen, calories, meal prep, nederlands
```

### Screenshots Needed
- iPhone 6.5": 6 screenshots (1284x2778)
- iPad 12.9": 6 screenshots (2048x2732)
- Android phone: 8 screenshots (1080x1920 minimum)

**Screenshot ideas:**
1. Recipe grid (home screen)
2. Recipe detail with photo
3. Ingredient list with scaling
4. Filter options
5. Search results
6. Article list
7. Profile with preferences
8. Similar recipes

---

## 🔧 COMMON ISSUES

### iOS Build Fails
```bash
# Clean and rebuild
cd ios
pod deintegrate
pod install
cd ..
flutter clean
flutter build ios
```

### Android Signing Error
- Verify key.properties exists
- Check passwords are correct
- Ensure .jks file is in android/app/

### App Rejected
**Common reasons:**
- Missing privacy policy
- Incomplete metadata
- Screenshots don't match app
- Crashlytics not set up

**Solutions:**
- Add privacy policy to website
- Complete all App Store Connect fields
- Use actual app screenshots
- Test thoroughly before submitting

---

## ✅ PRE-LAUNCH CHECKLIST

- [ ] App tested on real iOS device
- [ ] App tested on real Android device
- [ ] No crashes or errors
- [ ] All features work
- [ ] Images load properly
- [ ] Login/logout works
- [ ] Recipe filtering works
- [ ] Portion scaling works
- [ ] Privacy policy published
- [ ] Support email set up
- [ ] App icons added
- [ ] Screenshots taken
- [ ] Description written
- [ ] Keywords researched
- [ ] Test accounts created

---

## 📊 POST-LAUNCH MONITORING

### Track These Metrics:
1. **Downloads**: App Store Connect / Play Console
2. **Crashes**: Firebase Crashlytics (recommended)
3. **User retention**: Analytics
4. **Reviews**: Read and respond
5. **Recipe views**: Track in database

### Recommended Tools:
- **Analytics**: Firebase Analytics (free)
- **Crash reporting**: Firebase Crashlytics (free)
- **User feedback**: In-app feedback form
- **A/B testing**: Firebase Remote Config

### Update Schedule:
- **Bug fixes**: As needed
- **New recipes**: Weekly
- **Feature updates**: Monthly
- **Major versions**: Quarterly

---

## 🚀 LAUNCH DAY CHECKLIST

- [ ] Final testing completed
- [ ] Supabase database backed up
- [ ] Support email monitored
- [ ] Social media posts ready
- [ ] Press release sent (optional)
- [ ] Friends/family notified
- [ ] App Store links ready to share
- [ ] Monitoring tools active
- [ ] Ready to handle feedback

**Congratulations on launching! 🎉**

---

## 📞 SUPPORT RESOURCES

**Flutter:**
- Docs: https://docs.flutter.dev
- Community: https://flutter.dev/community

**App Store:**
- Guidelines: https://developer.apple.com/app-store/review/guidelines/
- Support: https://developer.apple.com/support/

**Google Play:**
- Guidelines: https://play.google.com/about/developer-content-policy/
- Support: https://support.google.com/googleplay/android-developer

**Supabase:**
- Docs: https://supabase.com/docs
- Discord: https://discord.supabase.com

---

**Good luck with your launch! 🚀**

Remember: Every successful app started with version 1.0. You can always improve and add features later!
