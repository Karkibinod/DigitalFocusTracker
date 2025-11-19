# Digital Focus Tracker - Technical Architecture

## System Overview

Digital Focus Tracker is a cross-platform productivity monitoring system consisting of:
- **Native iOS Application** (Swift/SwiftUI)
- **Web Dashboard** (React.js with Firebase)
- **Backend Services** (Firebase Firestore & Authentication)

## Architecture Diagram

```
┌─────────────────┐         ┌──────────────────┐         ┌─────────────────┐
│  iOS Tracker   │────────▶│  Firebase Cloud  │◀────────│  Web Dashboard  │
│   (Swift)      │  Sync   │   (Firestore)    │  Fetch  │    (React)       │
└─────────────────┘         └──────────────────┘         └─────────────────┘
       │                              │
       │                              │
       ▼                              ▼
┌─────────────────┐         ┌──────────────────┐
│ Local JSON      │         │  Firebase Auth   │
│ Staging         │         │  (User Auth)     │
└─────────────────┘         └──────────────────┘
```

## Component Architecture

### 1. Native iOS Tracker

#### Core Components

**AppMonitorService.swift**
- **Purpose**: Core monitoring service that tracks app usage
- **Key Features**:
  - 24/7 monitoring when screen is active
  - Screen-on/off state detection
  - Permission management
  - Session lifecycle management
- **Dependencies**: UIKit, Foundation
- **State Management**: `@Published` properties for reactive updates

**AppSession.swift**
- **Purpose**: Data model for app usage sessions
- **Structure**:
  ```swift
  struct AppSession {
    id: String
    appName: String
    appBundleId: String
    startTime: Date
    endTime: Date
    duration: TimeInterval
    isProductive: Bool
    userId: String
  }
  ```

**LocalJSONStaging.swift**
- **Purpose**: Local data staging before cloud synchronization
- **Functionality**:
  - Save sessions to local JSON files
  - Load staged collections
  - Remove files after successful sync
  - File management in app documents directory

**ContentView.swift**
- **Purpose**: Main UI for testing and monitoring status
- **Features**: Permission requests, monitoring controls, session display

#### Data Flow (iOS)

1. **Monitoring Loop**:
   - Timer checks current app every 5 seconds
   - Only logs when `isScreenActive() == true`
   - Detects app switches and creates new sessions

2. **Session Creation**:
   - Start time recorded when app becomes active
   - End time recorded when app switches or screen turns off
   - Minimum session duration: 5 seconds

3. **Data Staging**:
   - Session saved to local JSON file immediately
   - File stored in `Documents/AppSessionsStaging/`
   - Filename format: `session_{id}_{timestamp}.json`

4. **Cloud Sync** (Production):
   - Staged files uploaded to Firestore
   - Files removed after successful upload
   - Retry logic for failed uploads

### 2. Web Dashboard

#### Core Components

**App.jsx**
- **Purpose**: Main application component
- **Features**:
  - Firebase authentication flow
  - Session data fetching
  - Multi-level reporting (Daily/Weekly/Monthly)
  - Tab-based navigation
- **State Management**: React hooks (useState, useEffect, useMemo)

**CalendarView.jsx**
- **Purpose**: 24-hour calendar visualization
- **Optimization**: Uses `useMemo` for performance
- **Features**:
  - Hour-by-hour breakdown (00:00 to 23:59)
  - Color-coded blocks (Green: Productive, Red: Unproductive)
  - Responsive rendering

**HeaderCard.jsx**
- **Purpose**: Reusable summary card component
- **Displays**: Title, value, subtitle, icon

**authService.js**
- **Purpose**: Firebase authentication utilities
- **Functions**:
  - `signIn(email, password)`
  - `signUp(email, password)`
  - `logout()`
  - `onAuthChange(callback)`

#### Data Flow (Web)

1. **Authentication**:
   - User signs in/up via Firebase Auth
   - Auth state listener updates UI
   - Protected routes ensure authenticated access

2. **Data Fetching**:
   - Query Firestore for user's sessions
   - Filter by date range (today/week/month)
   - Order by start time

3. **Data Aggregation**:
   - Calculate productive/unproductive time
   - Compute productivity scores
   - Aggregate by time period

4. **Rendering**:
   - Memoized calculations prevent unnecessary re-renders
   - Calendar view optimized with useMemo
   - Responsive grid layouts

## Database Schema

### Firestore Collections

#### `appSessions`
```javascript
{
  id: string (auto-generated),
  userId: string,
  appName: string,
  appBundleId: string,
  startTime: timestamp,
  endTime: timestamp,
  duration: number (seconds),
  isProductive: boolean
}
```

**Indexes Required**:
- `userId` (ascending) + `startTime` (ascending)
- `userId` (ascending) + `startTime` (descending)

#### `users` (optional, for extended user data)
```javascript
{
  userId: string,
  email: string,
  createdAt: timestamp,
  preferences: {
    dailyGoal: number,
    weeklyGoal: number,
    monthlyGoal: number
  }
}
```

## Screen-On Monitoring Logic

### Implementation Details

The iOS tracker implements strict screen-on monitoring:

1. **Screen State Detection**:
   - Listens to `UIApplication.willResignActiveNotification` (screen off)
   - Listens to `UIApplication.didBecomeActiveNotification` (screen on)
   - Checks `UIApplication.shared.applicationState == .active`

2. **Session Logging Rules**:
   - ✅ Log session: Screen ON + App active
   - ❌ Don't log: Screen OFF or App in background
   - ⏸️ Pause logging: When screen turns off mid-session

3. **State Transitions**:
   ```
   Screen ON → Start/Continue monitoring
   Screen OFF → Pause monitoring, end current session
   Screen ON (again) → Resume monitoring, start new session
   ```

## Performance Optimizations

### iOS Side
- Timer-based checking (5-second intervals) instead of continuous polling
- Efficient JSON encoding/decoding
- Local staging reduces cloud API calls
- Background task management

### Web Side
- **React.useMemo**: Memoizes expensive calculations
- **Lazy Loading**: Components load on demand
- **Efficient Queries**: Firestore queries with proper indexes
- **Responsive Rendering**: Only re-render changed components

## Security Considerations

1. **Authentication**: Firebase Auth handles user authentication
2. **Data Isolation**: Queries filtered by `userId`
3. **API Keys**: Stored in environment variables (not in code)
4. **Permissions**: iOS requires explicit user permission for app monitoring

## External Integration Points

### EXTERNAL_API_KEY
The web dashboard includes a placeholder for external calendar integration:
- Location: `App.jsx` (constant declaration)
- Purpose: Potential integration with Google Calendar, Apple Calendar, etc.
- Usage: Would be used for syncing productivity data with external calendar systems

## File Structure

```
DigitalFocusTracker/
├── native-ios/
│   └── DigitalFocusTracker/
│       ├── Services/
│       │   └── AppMonitorService.swift
│       ├── Data/
│       │   ├── AppSession.swift
│       │   └── LocalJSONStaging.swift
│       └── ContentView.swift
├── web-dashboard/
│   └── src/
│       ├── components/
│       │   ├── CalendarView.jsx
│       │   └── HeaderCard.jsx
│       ├── utils/
│       │   └── authService.js
│       └── App.jsx
└── shared-config/
    ├── firebase-config.json
    └── productive-apps.json
```

## Future Enhancements

1. **Real iOS App Monitoring**: Replace simulation with actual iOS APIs
2. **Background Sync**: Implement background task for data synchronization
3. **Push Notifications**: Alert users about productivity goals
4. **Export Features**: CSV/PDF export of productivity reports
5. **Goal Setting**: User-configurable daily/weekly/monthly goals
6. **App Categories**: User-defined app categorization
7. **Time Blocking**: Schedule productive time blocks

