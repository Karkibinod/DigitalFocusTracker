# iOS App Setup & Run Instructions

## Quick Start

### Option 1: Create New Xcode Project (Recommended)

1. **Open Xcode**
   - Launch Xcode from Applications or Spotlight

2. **Create New Project**
   - File → New → Project
   - Select **iOS** → **App**
   - Click **Next**

3. **Configure Project**
   - **Product Name**: `DigitalFocusTracker`
   - **Team**: Select your development team (or leave blank for simulator)
   - **Organization Identifier**: `com.digitalfocustracker`
   - **Bundle Identifier**: `com.digitalfocustracker.app` (auto-generated)
   - **Interface**: **SwiftUI**
   - **Language**: **Swift**
   - **Storage**: Use Core Data (unchecked)
   - **Include Tests**: (optional)
   - Click **Next**

4. **Save Location**
   - Navigate to: `/Users/binod/Desktop/DigitalFocusTracker/native-ios/`
   - **IMPORTANT**: Uncheck "Create Git repository" if you want to use the main repo
   - Click **Create**

5. **Add Existing Files**
   - Delete the default `ContentView.swift` and `App.swift` files Xcode created
   - Right-click on the project in Navigator → **Add Files to "DigitalFocusTracker"...**
   - Navigate to `DigitalFocusTracker/` folder
   - Select all Swift files:
     - `App.swift`
     - `ContentView.swift`
     - `ProductivityAppLogic.swift`
     - `Data/AppSession.swift`
     - `Data/LocalJSONStaging.swift`
     - `Services/AppMonitorService.swift`
   - Make sure **"Copy items if needed"** is **unchecked** (files are already in place)
   - Make sure **"Create groups"** is selected
   - Click **Add**

6. **Add Resources**
   - Right-click on project → **Add Files to "DigitalFocusTracker"...**
   - Navigate to `Resources/GoogleService-Info.plist`
   - Select the file and click **Add**

7. **Configure Info.plist**
   - The project should have an Info.plist
   - Update it with the one from `native-ios/Info.plist` if needed

### Option 2: Use Command Line (Advanced)

If you prefer command line, you can use `xcodegen` or manually create the project structure.

## Running the App

### On iOS Simulator

1. **Select Simulator**
   - In Xcode toolbar, click the device selector (next to the play button)
   - Choose an iOS Simulator (e.g., "iPhone 15 Pro" or "iPad Pro")

2. **Build and Run**
   - Press `Cmd + R` or click the **Play** button
   - Xcode will build and launch the app in the simulator

3. **Test the App**
   - The app should show the Digital Focus Tracker interface
   - Tap "Request Permission" to simulate permission grant
   - Tap "Start Monitoring" to begin tracking
   - Switch between apps to see sessions being logged

### On Physical Device

1. **Connect Device**
   - Connect your iPhone/iPad via USB
   - Trust the computer on your device if prompted

2. **Configure Signing**
   - Select your project in Navigator
   - Go to **Signing & Capabilities** tab
   - Select your **Team** (requires Apple Developer account)
   - Xcode will automatically manage provisioning

3. **Select Device**
   - In device selector, choose your connected device

4. **Build and Run**
   - Press `Cmd + R`
   - On first run, you may need to trust the developer on your device:
     - Settings → General → VPN & Device Management
     - Trust the developer certificate

## Project Structure in Xcode

After adding files, your project should look like:

```
DigitalFocusTracker
├── App.swift
├── ContentView.swift
├── ProductivityAppLogic.swift
├── Data/
│   ├── AppSession.swift
│   └── LocalJSONStaging.swift
├── Services/
│   └── AppMonitorService.swift
└── Resources/
    └── GoogleService-Info.plist
```

## Troubleshooting

### Build Errors

**Error: "Cannot find type 'AppSession' in scope"**
- Make sure all Swift files are added to the target
- Check Target Membership in File Inspector (right panel)

**Error: "Missing required module 'SwiftUI'"**
- Ensure deployment target is iOS 16.0 or later
- Project Settings → General → Minimum Deployments → iOS 16.0

**Error: "GoogleService-Info.plist not found"**
- Make sure the file is added to the project
- Check it's included in the app target (Target Membership)

### Runtime Issues

**App crashes on launch**
- Check Console for error messages
- Verify all files are properly added to the target
- Check Info.plist is correctly configured

**Permission not working**
- This is simulated in the current implementation
- In production, you'll need actual iOS permission APIs

## Next Steps

1. **Add Firebase SDK** (REQUIRED - for Firebase configuration):
   - Open your Xcode project
   - Go to **File → Add Packages...** (or press `Cmd + Shift + K` then `Cmd + Shift + .`)
   - In the search box, enter: `https://github.com/firebase/firebase-ios-sdk`
   - Select **Up to Next Major Version** (or latest stable version)
   - Click **Add Package**
   - Select the following products (check the boxes):
     - ✅ **FirebaseCore** (REQUIRED)
     - ✅ **FirebaseAuth** (for authentication)
     - ✅ **FirebaseFirestore** (for database)
   - Click **Add Package**
   - Wait for package resolution to complete
   - The Firebase modules should now be available in your project

2. **Update GoogleService-Info.plist**:
   - Replace placeholder values with your actual Firebase config
   - Download from Firebase Console

3. **Test Monitoring**:
   - Start monitoring in the app
   - Check console logs for session creation
   - Verify JSON files are created in Documents directory

## Development Tips

- Use Xcode's **Debug Console** to see print statements
- Check **Documents** folder in simulator for staged JSON files:
  - Window → Devices and Simulators
  - Select your simulator
  - Click "Open Container" for the app
  - Navigate to Documents/AppSessionsStaging/

- Use **Breakpoints** to debug monitoring logic
- Check **Console** for permission and monitoring status messages

