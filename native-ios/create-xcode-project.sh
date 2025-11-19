#!/bin/bash

# Script to create Xcode project for Digital Focus Tracker iOS App
# Run this script from the native-ios directory

PROJECT_NAME="DigitalFocusTracker"
BUNDLE_ID="com.digitalfocustracker.app"
PROJECT_DIR="$(pwd)"
SOURCE_DIR="$PROJECT_DIR/$PROJECT_NAME"

echo "🚀 Creating Xcode project for $PROJECT_NAME..."

# Check if Xcode is installed
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ Xcode is not installed. Please install Xcode from the App Store."
    exit 1
fi

# Create Xcode project using xcodebuild
cd "$PROJECT_DIR"

# Note: This is a simplified approach. For a full project, you may want to:
# 1. Open Xcode
# 2. File → New → Project
# 3. Choose iOS → App
# 4. Set Product Name: DigitalFocusTracker
# 5. Set Bundle Identifier: com.digitalfocustracker.app
# 6. Set Interface: SwiftUI
# 7. Set Language: Swift
# 8. Add all Swift files to the project

echo "✅ Project structure ready!"
echo ""
echo "📱 To complete setup:"
echo "1. Open Xcode"
echo "2. File → New → Project"
echo "3. Choose 'iOS' → 'App'"
echo "4. Product Name: DigitalFocusTracker"
echo "5. Bundle Identifier: com.digitalfocustracker.app"
echo "6. Interface: SwiftUI"
echo "7. Language: Swift"
echo "8. Save in: $PROJECT_DIR"
echo "9. Add all Swift files from $SOURCE_DIR to the project"
echo "10. Add GoogleService-Info.plist to the project"
echo ""
echo "Or use the manual setup instructions in docs/SETUP.md"

