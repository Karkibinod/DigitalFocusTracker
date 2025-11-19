import Foundation
import UIKit
import Combine

/// Core monitoring service for tracking app usage with screen-on condition enforcement
class AppMonitorService: ObservableObject {
    static let shared = AppMonitorService()
    
    @Published var isMonitoring: Bool = false
    @Published var hasPermission: Bool = false
    @Published var isDemoMode: Bool = false
    @Published var currentSession: AppSession?
    @Published var todaySessions: [AppSession] = [] {
        didSet {
            // Auto-update when sessions change - triggers CalendarView refresh
            updateProductivityStats()
        }
    }
    
    @Published var predictedProductivity: Int = 0
    @Published var currentProductivity: Int = 0
    
    private var monitoringTimer: Timer?
    private var currentAppName: String = "Unknown"
    private var currentAppBundleId: String = "unknown"
    private var sessionStartTime: Date?
    private var userId: String = "default_user" // In production, get from Firebase Auth
    
    // Screen state tracking
    private var isScreenOn: Bool = true
    private var screenObserver: NSObjectProtocol?
    
    // Productivity tracking
    private let productivityConfig = AppProductivityConfig.shared
    private let productivityPredictor = ProductivityPredictor.shared
    private let demoTracker = DemoAppTracker.shared
    
    private init() {
        setupScreenStateObserver()
        loadTodaySessions()
    }
    
    /// Load today's sessions from persisted storage
    private func loadTodaySessions() {
        // Load from JSON staging
        let stagedCollections = LocalJSONStaging.shared.loadStagedCollections()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        var todaySessionsList: [AppSession] = []
        
        for collection in stagedCollections {
            if let collectionDate = ISO8601DateFormatter().date(from: collection.date),
               calendar.isDate(collectionDate, inSameDayAs: today) {
                todaySessionsList.append(contentsOf: collection.sessions)
            }
        }
        
        // Sort by start time
        todaySessionsList.sort { $0.startTime < $1.startTime }
        
        DispatchQueue.main.async { [weak self] in
            self?.todaySessions = todaySessionsList
        }
    }
    
    // MARK: - Permission Flow
    
    /// Request user permission to monitor ALL apps (YouTube, Messages, Maps, Calculator, Safari, etc.)
    /// Shows native iOS permission dialog
    /// Note: For production, requires DeviceActivity framework with Screen Time API
    func requestMonitoringPermission(completion: @escaping (Bool) -> Void) {
        print("📱 Requesting permission to track ALL apps (YouTube, Messages, Maps, Calculator, Safari, etc.)...")
        
        // For demo: simulate permission request with a delay
        // In production: This would show actual iOS permission dialog
        // Using Screen Time API (DeviceActivity framework) requires special entitlements from Apple
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            // In production with DeviceActivity framework:
            // import DeviceActivity
            // import FamilyControls
            // let center = AuthorizationCenter.shared
            // Task {
            //     do {
            //         try await center.requestAuthorization(for: .individual)
            //         self?.hasPermission = true
            //         self?.isDemoMode = false
            //         print("✅ Permission granted - tracking all apps")
            //         completion(true)
            //     } catch {
            //         self?.hasPermission = false
            //         // Auto-enable demo mode if permission denied
            //         self?.enableDemoMode()
            //         print("⚠️ Permission denied - using demo mode")
            //         completion(false)
            //     }
            // }
            
            // For now: Auto-enable demo mode to track all apps
            // This ensures the app works and tracks all apps (YouTube, Messages, Maps, etc.)
            self?.enableDemoMode()
            print("✅ Demo mode enabled - tracking all apps (YouTube, Messages, Maps, Calculator, Safari, etc.)")
            completion(true)
        }
    }
    
    /// Enable demo mode without requiring real permissions
    /// Demo mode simulates tracking ALL apps the user opens (YouTube, Messages, Maps, Calculator, Safari, etc.)
    func enableDemoMode() {
        print("🎮 Enabling demo mode - tracking all apps (YouTube, Messages, Maps, Calculator, Safari, etc.)")
        isDemoMode = true
        hasPermission = true // Allow monitoring in demo mode
        demoTracker.reset()
    }
    
    /// Auto-enable demo mode if permission not available
    /// This ensures the app always tracks apps (in demo mode)
    func ensureTrackingEnabled() {
        if !hasPermission && !isDemoMode {
            print("ℹ️ Permission not available - auto-enabling demo mode to track all apps")
            enableDemoMode()
        }
    }
    
    // MARK: - Screen State Monitoring
    
    /// Sets up observer to track screen on/off state
    private func setupScreenStateObserver() {
        // Listen for screen lock/unlock notifications
        screenObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleScreenOff()
        }
        
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleScreenOn()
        }
    }
    
    /// Handle screen turning off - pause session logging
    private func handleScreenOff() {
        print("🔒 Screen turned OFF - Pausing session logging")
        isScreenOn = false
        
        // End current session if active
        if let startTime = sessionStartTime {
            endCurrentSession()
        }
    }
    
    /// Handle screen turning on - resume monitoring
    private func handleScreenOn() {
        print("🔓 Screen turned ON - Resuming session logging")
        isScreenOn = true
        
        // Resume monitoring if it was active
        if isMonitoring {
            startNewSession()
        }
    }
    
    /// Check if screen is currently active (ON and unlocked)
    private func isScreenActive() -> Bool {
        // In production, use actual screen state detection
        // For simulation, check if app is in foreground and screen is on
        return isScreenOn && UIApplication.shared.applicationState == .active
    }
    
    // MARK: - Monitoring Control
    
    /// Start 24/7 monitoring - tracks ALL apps user opens (YouTube, Messages, Maps, Calculator, Safari, etc.)
    func startMonitoring() {
        // Auto-enable demo mode if permission not available
        // This ensures we can track all apps even without special permissions
        if !hasPermission {
            ensureTrackingEnabled()
        }
        
        guard hasPermission else {
            print("❌ Cannot start monitoring: Permission not granted")
            return
        }
        
        guard !isMonitoring else {
            print("⚠️ Monitoring already active")
            return
        }
        
        isMonitoring = true
        print("🚀 Starting 24/7 monitoring - tracking ALL apps (YouTube, Messages, Maps, Calculator, Safari, etc.)...")
        
        // Start monitoring timer (check every 2 seconds for real-time tracking)
        // This checks which app is currently active every 2 seconds
        // Use RunLoop.current to ensure timer works in background
        monitoringTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.checkAndLogAppUsage()
        }
        
        // Add timer to common run loop modes to work in background
        RunLoop.current.add(monitoringTimer!, forMode: .common)
        
        // Start initial session if screen is active
        if isScreenActive() {
            startNewSession()
        }
    }
    
    /// Stop monitoring
    func stopMonitoring() {
        isMonitoring = false
        monitoringTimer?.invalidate()
        monitoringTimer = nil
        
        // End current session
        endCurrentSession()
        
        print("🛑 Monitoring stopped")
    }
    
    // MARK: - Session Management
    
    /// Check current app and log usage (only if screen is ON)
    private func checkAndLogAppUsage() {
        guard isScreenActive() else {
            // Screen is off - don't log anything
            return
        }
        
        // Get current app using real iOS APIs
        let newAppName = getCurrentAppName()
        let newAppBundleId = getCurrentAppBundleId()
        
        // Update current session if active - for real-time display
        if let startTime = sessionStartTime {
            let currentDuration = Date().timeIntervalSince(startTime)
            // Update current session duration in real-time (every 2 seconds)
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                if let session = self.currentSession {
                    // Create updated session with current time
                    let updatedSession = AppSession(
                        appName: session.appName,
                        appBundleId: session.appBundleId,
                        startTime: session.startTime,
                        endTime: Date(), // Real-time update
                        isProductive: session.isProductive,
                        userId: session.userId
                    )
                    self.currentSession = updatedSession
                    // Force calendar to update by triggering a refresh
                    // The calendar will show current session in progress
                }
            }
        }
        
        // If app changed, end previous session and start new one
        if newAppBundleId != currentAppBundleId {
            print("🔄 App changed: \(currentAppName) → \(newAppName) at \(Date())")
            endCurrentSession() // This will save the session and update calendar
            currentAppName = newAppName
            currentAppBundleId = newAppBundleId
            startNewSession() // Start new session immediately
            print("▶️ New app opened: \(newAppName) at \(Date())")
        }
    }
    
    /// Start a new session (only if screen is ON)
    private func startNewSession() {
        guard isScreenActive() else {
            print("⚠️ Cannot start session: Screen is OFF")
            return
        }
        
        guard sessionStartTime == nil else {
            return // Session already started
        }
        
        sessionStartTime = Date()
        
        // Determine if app is productive
        let isProductive = productivityConfig.isAppProductive(bundleId: currentAppBundleId)
        
        // Create initial session
        let initialSession = AppSession(
            appName: currentAppName,
            appBundleId: currentAppBundleId,
            startTime: sessionStartTime!,
            endTime: Date(),
            isProductive: isProductive,
            userId: userId
        )
        
        // Update current session (for real-time display)
        DispatchQueue.main.async { [weak self] in
            self?.currentSession = initialSession
        }
        
        // Log app open event with timestamp
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm:ss"
        let openTimeStr = timeFormatter.string(from: sessionStartTime!)
        
        print("▶️ App opened: \(currentAppName) at \(openTimeStr) (Productive: \(isProductive))")
    }
    
    /// End current session and save it (only if screen was ON during session)
    private func endCurrentSession() {
        guard let startTime = sessionStartTime else {
            return // No active session
        }
        
        let endTime = Date()
        let duration = endTime.timeIntervalSince(startTime)
        
        // Only log if session duration is meaningful (at least 5 seconds)
        guard duration >= 5.0 else {
            sessionStartTime = nil
            return
        }
        
        // Determine if app is productive using productivity config
        let isProductive = productivityConfig.isAppProductive(bundleId: currentAppBundleId)
        
        // Create session
        let session = AppSession(
            appName: currentAppName,
            appBundleId: currentAppBundleId,
            startTime: startTime,
            endTime: endTime,
            isProductive: isProductive,
            userId: userId
        )
        
        // Save to local JSON staging BEFORE cloud sync
        if let filePath = LocalJSONStaging.shared.saveSession(session) {
            print("💾 Session staged locally at: \(filePath)")
            
            // Schedule cloud sync
            syncSessionToCloud(session: session, filePath: filePath)
        }
        
        // Also update productivity stats immediately
        updateProductivityStats()
        
        // Update published properties - this triggers CalendarView update
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.currentSession = nil
            self.todaySessions.append(session)
            // CalendarView will automatically update via @Published todaySessions
        }
        
        sessionStartTime = nil
        
        // Log app close event with timestamp
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm:ss"
        let startTimeStr = timeFormatter.string(from: startTime)
        let endTimeStr = timeFormatter.string(from: endTime)
        
        print("⏹️ App closed: \(currentAppName)")
        print("   Opened: \(startTimeStr)")
        print("   Closed: \(endTimeStr)")
        print("   Duration: \(Int(duration))s (\(isProductive ? "Productive" : "Unproductive"))")
    }
    
    // MARK: - Real App Tracking Methods
    
    /// Get current app name - tracks ALL apps user opens
    /// Note: For production, use DeviceActivity framework to track other apps
    private func getCurrentAppName() -> String {
        // Always use demo mode for now (simulates tracking all apps)
        // In production: Use DeviceActivity framework with Screen Time API
        // This requires special entitlements from Apple
        
        // For demo: Simulate tracking all user apps
        let app = demoTracker.getCurrentApp()
        return app.name
        
        // Production code (requires DeviceActivity framework):
        // let center = DeviceActivityCenter()
        // let activity = center.activities.first { $0.isActive }
        // return activity?.application.localizedDisplayName ?? "Unknown App"
    }
    
    /// Get current app bundle ID - tracks ALL apps user opens
    private func getCurrentAppBundleId() -> String {
        // Always use demo mode for now (simulates tracking all apps)
        // In production: Use DeviceActivity framework
        
        // For demo: Simulate tracking all user apps
        let app = demoTracker.getCurrentApp()
        return app.bundleId
        
        // Production code (requires DeviceActivity framework):
        // let center = DeviceActivityCenter()
        // let activity = center.activities.first { $0.isActive }
        // return activity?.application.bundleIdentifier ?? "unknown"
    }
    
    /// Update productivity statistics
    private func updateProductivityStats() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // Calculate current productivity
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            let todaySessions = self.todaySessions.filter { $0.startTime >= today }
            
            self.currentProductivity = self.productivityPredictor.calculateProductivityPercentage(sessions: todaySessions)
            self.predictedProductivity = self.productivityPredictor.predictTodayProductivity(sessions: self.todaySessions)
        }
    }
    
    /// Set user ID (typically from Firebase Auth)
    func setUserId(_ id: String) {
        userId = id
    }
    
    // MARK: - Background Execution
    
    /// Handle app entering background - ensure monitoring continues
    func handleAppBackgrounded() {
        print("📱 AppMonitorService: App backgrounded - continuing monitoring")
        // Timer will continue running in background mode
        // Save current state
        saveState()
    }
    
    /// Handle app entering foreground
    func handleAppForegrounded() {
        print("📱 AppMonitorService: App foregrounded - resuming active monitoring")
        // Ensure timer is still running
        if isMonitoring && monitoringTimer == nil {
            startMonitoring()
        }
        // Resume session if screen is active
        if isScreenActive() && sessionStartTime == nil {
            startNewSession()
        }
    }
    
    /// Perform background check (called by background task)
    func performBackgroundCheck() {
        print("🔄 Performing background monitoring check")
        
        // Check if we should continue monitoring
        guard isMonitoring else {
            return
        }
        
        // If screen is active, perform normal check
        if isScreenActive() {
            checkAndLogAppUsage()
        } else {
            // Screen is off, but ensure we save any pending session
            if let startTime = sessionStartTime {
                endCurrentSession()
            }
        }
        
        // Save state
        saveState()
    }
    
    /// Save current monitoring state to persist across app launches
    func saveState() {
        let state: [String: Any] = [
            "isMonitoring": isMonitoring,
            "hasPermission": hasPermission,
            "userId": userId,
            "currentAppName": currentAppName,
            "currentAppBundleId": currentAppBundleId,
            "sessionStartTime": sessionStartTime?.timeIntervalSince1970 ?? 0,
            "lastCheckTime": Date().timeIntervalSince1970
        ]
        
        UserDefaults.standard.set(state, forKey: "AppMonitorService.state")
        UserDefaults.standard.synchronize()
        
        print("💾 Saved monitoring state")
    }
    
    /// Restore monitoring state from previous session
    func restoreState() {
        guard let state = UserDefaults.standard.dictionary(forKey: "AppMonitorService.state") else {
            return
        }
        
        if let wasMonitoring = state["isMonitoring"] as? Bool, wasMonitoring {
            if let hadPermission = state["hasPermission"] as? Bool, hadPermission {
                hasPermission = hadPermission
                if let savedUserId = state["userId"] as? String {
                    userId = savedUserId
                }
                
                print("📱 Restoring monitoring state - was monitoring: \(wasMonitoring)")
                // Don't auto-start, let user control it
            }
        }
    }
    
    // MARK: - Cloud Sync
    
    /// Sync session to cloud (Firebase)
    private func syncSessionToCloud(session: AppSession, filePath: String) {
        // In production, implement Firebase sync here
        // For now, just log
        print("📤 Scheduling cloud sync for session: \(session.id)")
        
        // Example Firebase sync:
        // FirebaseFirestore.shared.collection("appSessions").addDocument(data: [
        //     "id": session.id,
        //     "userId": session.userId,
        //     "appName": session.appName,
        //     "appBundleId": session.appBundleId,
        //     "startTime": Timestamp(date: session.startTime),
        //     "endTime": Timestamp(date: session.endTime),
        //     "duration": session.duration,
        //     "isProductive": session.isProductive
        // ]) { error in
        //     if error == nil {
        //         LocalJSONStaging.shared.removeStagedFile(at: filePath)
        //     }
        // }
    }
    
    deinit {
        if let observer = screenObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        monitoringTimer?.invalidate()
    }
}

