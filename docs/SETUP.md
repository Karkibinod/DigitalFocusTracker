# Digital Focus Tracker - Setup Guide

## Prerequisites

### For iOS Development
- macOS (latest version recommended)
- Xcode 14.0 or later
- iOS 16.0+ deployment target
- Swift 5.7+
- CocoaPods (for Firebase dependencies) or Swift Package Manager

### For Web Development
- Node.js 18.0 or later
- npm 9.0 or later (or yarn)
- Modern web browser (Chrome, Firefox, Safari, Edge)

### Firebase Setup
- Firebase account
- Firebase project created
- Firebase Authentication enabled
- Firestore database created

## Firebase Configuration

### 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Enter project name: `digital-focus-tracker`
4. Follow setup wizard
5. Enable Google Analytics (optional)

### 2. Enable Authentication

1. In Firebase Console, go to **Authentication**
2. Click **Get Started**
3. Enable **Email/Password** sign-in method
4. Save changes

### 3. Create Firestore Database

1. In Firebase Console, go to **Firestore Database**
2. Click **Create Database**
3. Start in **Production mode** (or Test mode for development)
4. Choose a location (closest to your users)
5. Click **Enable**

### 4. Set Up Firestore Indexes

Create the following composite indexes in Firestore:

**Index 1:**
- Collection: `appSessions`
- Fields:
  - `userId` (Ascending)
  - `startTime` (Ascending)

**Index 2:**
- Collection: `appSessions`
- Fields:
  - `userId` (Ascending)
  - `startTime` (Descending)

To create indexes:
1. Go to Firestore → Indexes
2. Click **Create Index**
3. Add fields as specified above
4. Click **Create**

### 5. Get Firebase Configuration

1. Go to Project Settings (gear icon)
2. Scroll to "Your apps"
3. Click **Web** icon (`</>`) to add web app
4. Register app with nickname
5. Copy the `firebaseConfig` object

## iOS Setup

### 1. Install Dependencies

#### Option A: Swift Package Manager (Recommended)

1. Open Xcode project
2. Go to **File → Add Packages**
3. Add Firebase iOS SDK:
   - URL: `https://github.com/firebase/firebase-ios-sdk`
   - Version: Latest stable
4. Select packages:
   - FirebaseAuth
   - FirebaseFirestore
   - FirebaseCore

#### Option B: CocoaPods

1. Navigate to `native-ios/` directory
2. Create `Podfile`:
   ```ruby
   platform :ios, '16.0'
   use_frameworks!

   target 'DigitalFocusTracker' do
     pod 'Firebase/Auth'
     pod 'Firebase/Firestore'
   end
   ```
3. Run: `pod install`
4. Open `.xcworkspace` file (not `.xcodeproj`)

### 2. Configure Firebase for iOS

1. In Firebase Console, click **iOS** icon to add iOS app
2. Enter Bundle ID: `com.digitalfocustracker.app`
3. Download `GoogleService-Info.plist`
4. Replace the placeholder file at:
   ```
   native-ios/Resources/GoogleService-Info.plist
   ```

### 3. Configure App Capabilities

1. In Xcode, select project target
2. Go to **Signing & Capabilities**
3. Add capabilities if needed:
   - Background Modes (for continuous monitoring)
   - App Groups (if sharing data with extensions)

### 4. Update Configuration Files

1. Open `shared-config/firebase-config.json`
2. Replace placeholder values with your Firebase config
3. Update `productive-apps.json` with your app categorization

### 5. Build and Run

1. Select target device or simulator
2. Press `Cmd + R` to build and run
3. Grant permissions when prompted

## Web Dashboard Setup

### 1. Install Dependencies

```bash
cd web-dashboard
npm install
```

This installs:
- React 18.2.0
- React DOM 18.2.0
- Firebase 10.7.1
- Tailwind CSS 3.3.6
- React Scripts 5.0.1

### 2. Configure Firebase

1. Copy Firebase web config from Firebase Console
2. Open `web-dashboard/src/utils/authService.js`
3. Replace the `firebaseConfig` object with your actual config:

```javascript
const firebaseConfig = {
  apiKey: "YOUR_ACTUAL_API_KEY",
  authDomain: "YOUR_PROJECT_ID.firebaseapp.com",
  projectId: "YOUR_PROJECT_ID",
  storageBucket: "YOUR_PROJECT_ID.appspot.com",
  messagingSenderId: "YOUR_SENDER_ID",
  appId: "YOUR_APP_ID"
};
```

### 3. Configure Environment Variables (Optional)

Create `.env` file in `web-dashboard/`:

```env
REACT_APP_EXTERNAL_API_KEY=your_external_api_key_here
REACT_APP_FIREBASE_API_KEY=your_firebase_api_key
REACT_APP_FIREBASE_PROJECT_ID=your_project_id
```

### 4. Build Tailwind CSS

Tailwind is configured via `tailwind.config.js`. The build process will automatically process CSS during development.

### 5. Start Development Server

```bash
npm start
```

The app will open at `http://localhost:3000`

### 6. Build for Production

```bash
npm run build
```

Output will be in `web-dashboard/build/` directory.

## Testing the Setup

### iOS Testing

1. **Permission Flow**:
   - Launch app
   - Tap "Request Permission"
   - Verify permission granted

2. **Monitoring**:
   - Tap "Start Monitoring"
   - Switch between apps
   - Verify sessions are logged
   - Check staged JSON files in Documents directory

3. **Screen State**:
   - Start monitoring
   - Lock device (screen off)
   - Unlock device
   - Verify monitoring resumes

### Web Dashboard Testing

1. **Authentication**:
   - Open `http://localhost:3000`
   - Create new account
   - Sign in with credentials
   - Verify dashboard loads

2. **Data Display**:
   - Verify calendar view renders
   - Check summary cards show data
   - Switch between Daily/Weekly/Monthly tabs
   - Verify responsive design

## Troubleshooting

### iOS Issues

**Issue**: Permission denied
- **Solution**: Check Info.plist for required permission descriptions
- Verify app has necessary entitlements

**Issue**: Firebase connection failed
- **Solution**: Verify `GoogleService-Info.plist` is correct
- Check Bundle ID matches Firebase project
- Ensure Firebase SDK is properly installed

**Issue**: Sessions not saving
- **Solution**: Check Documents directory permissions
- Verify LocalJSONStaging directory exists
- Check console logs for errors

### Web Dashboard Issues

**Issue**: Firebase auth not working
- **Solution**: Verify firebase config in `authService.js`
- Check Firebase Authentication is enabled
- Verify email/password sign-in method is enabled

**Issue**: No data displayed
- **Solution**: Check Firestore rules allow read access
- Verify user is authenticated
- Check browser console for errors
- Verify Firestore indexes are created

**Issue**: Calendar not rendering
- **Solution**: Check browser console for JavaScript errors
- Verify sessions data format matches expected structure
- Check Tailwind CSS is properly configured

### Firestore Rules

For development, use these rules (update for production):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /appSessions/{sessionId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.userId;
      allow create: if request.auth != null && request.auth.uid == request.resource.data.userId;
    }
  }
}
```

## Deployment

### iOS Deployment

1. Configure App Store Connect
2. Archive build in Xcode
3. Upload to App Store
4. Submit for review

### Web Dashboard Deployment

#### Option 1: Firebase Hosting

```bash
npm install -g firebase-tools
firebase login
firebase init hosting
# Select existing project
# Set public directory to: build
# Configure as single-page app: Yes
npm run build
firebase deploy
```

#### Option 2: Other Hosting Services

1. Build the app: `npm run build`
2. Upload `build/` directory to your hosting service
3. Configure redirects for React Router (if used)

## Next Steps

1. Customize productive apps list in `productive-apps.json`
2. Set up user goals and preferences
3. Configure notifications (optional)
4. Set up analytics tracking
5. Implement additional features from roadmap

## Support

For issues or questions:
- Check Firebase Console for errors
- Review Xcode console logs
- Check browser developer tools
- Review Firestore data directly in console

