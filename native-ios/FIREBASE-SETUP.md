# Firebase Setup Instructions

## Quick Fix: Add Firebase to Your Xcode Project

The error `No such module 'FirebaseCore'` means Firebase hasn't been added as a dependency yet. Follow these steps:

### Step 1: Open Xcode Project
1. Open `DigitalFocusTracker.xcodeproj` in Xcode
2. Make sure you're viewing the project navigator (left sidebar)

### Step 2: Add Firebase Package
1. In Xcode, go to **File → Add Packages...**
   - Or use shortcut: `Cmd + Shift + .` (Command + Shift + Period)
   
2. In the search box at top-right, paste this URL:
   ```
   https://github.com/firebase/firebase-ios-sdk
   ```

3. Wait for Xcode to resolve the package (you'll see a progress indicator)

4. Select **Up to Next Major Version** (e.g., "10.25.0" or latest)
   - Or choose "Exact Version" if you need a specific version

5. Click **Add Package**

### Step 3: Select Firebase Products
When prompted to "Choose Package Products for DigitalFocusTracker":

**REQUIRED:**
- ✅ **FirebaseCore** - Core Firebase functionality (MUST HAVE)

**RECOMMENDED:**
- ✅ **FirebaseAuth** - User authentication (login/signup)
- ✅ **FirebaseFirestore** - Cloud database (storing sessions)

**OPTIONAL:**
- ⬜ FirebaseAnalytics - Analytics (optional)
- ⬜ FirebaseMessaging - Push notifications (optional)

6. Click **Add Package** again

### Step 4: Verify Installation
1. Wait for Xcode to download and integrate the packages
2. You should see Firebase packages in your Project Navigator under "Package Dependencies"
3. Build the project (`Cmd + B`)
4. The error should be gone!

### Step 5: Verify GoogleService-Info.plist
Make sure `GoogleService-Info.plist` is:
1. Added to your Xcode project
2. Included in the app target (check Target Membership in File Inspector)
3. Contains valid Firebase configuration (download from Firebase Console if needed)

## Troubleshooting

### Error: "Could not resolve package dependencies"
- Check your internet connection
- In Xcode: **File → Packages → Reset Package Caches**
- Try again

### Error: "Multiple commands produce..."
- Clean build folder: **Product → Clean Build Folder** (`Cmd + Shift + K`)
- Build again

### Still Getting "No such module 'FirebaseCore'"
1. Make sure you selected **FirebaseCore** in Step 3 above
2. Close and reopen Xcode
3. Clean build folder (`Cmd + Shift + K`)
4. Delete Derived Data:
   - Xcode → Settings → Locations
   - Click arrow next to Derived Data path
   - Delete the folder for your project
   - Rebuild

## Alternative: Using CocoaPods

If you prefer CocoaPods instead of Swift Package Manager:

1. Navigate to project directory:
   ```bash
   cd native-ios/DigitalFocusTracker
   ```

2. Create `Podfile`:
   ```ruby
   platform :ios, '16.0'
   use_frameworks!

   target 'DigitalFocusTracker' do
     pod 'Firebase/Core'
     pod 'Firebase/Auth'
     pod 'Firebase/Firestore'
   end
   ```

3. Install pods:
   ```bash
   pod install
   ```

4. Open `.xcworkspace` (NOT `.xcodeproj`):
   ```bash
   open DigitalFocusTracker.xcworkspace
   ```

## Verify Firebase is Working

After adding Firebase, you can verify it's working:

1. Build the project (`Cmd + B`) - should succeed without errors
2. Run the app - check console for Firebase initialization messages
3. Look for log: `✅ Firebase configured successfully` (if you add logging)

## Need Help?

- Firebase iOS SDK Documentation: https://firebase.google.com/docs/ios/setup
- Swift Package Manager Guide: https://developer.apple.com/documentation/swift_packages

