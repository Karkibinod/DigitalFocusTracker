import Foundation
import UIKit

/// Core monitoring service for tracking app usage with screen-on condition enforcement
class AppMonitorService: ObservableObject {
    static let shared = AppMonitorService()
    
    @Published var isMonitoring: Bool = false
    @Published var hasPermission: Bool = false
    @Published var currentSession: AppSession?
    @Published var todaySessions: [AppSession] = []
    
    private var monitoringTimer: Timer?
    private var currentAppName: String = "Unknown"
    private var currentAppBundleId: String = "unknown"
    private var sessionStartTime: Date?
    private var userId: String = "default_user" // In production, get from Firebase Auth
    
    // Screen state tracking
    private var isScreenOn: Bool = true
    private var screenObserver: NSObjectProtocol?
    
    private init() {
        setupScreenStateObserver()
    }
    
    // MARK: - Permission Flow
    
    /// Simulates requesting user permission to monitor screen activity and running applications
    /// In production, this would trigger actual iOS permission dialogs
    func requestMonitoringPermission(completion: @escaping (Bool) -> Void) {
        print("📱 Requesting monitoring permission...")
        
        // Simulate permission request flow
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            // In production, check actual iOS permissions here
            // For simulation, we'll grant permission
            self?.hasPermission = true
            print("✅ Monitoring permission granted")
            completion(true)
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
    
    /// Start 24/7 monitoring (only logs when screen is ON)
    func startMonitoring() {
        guard hasPermission else {
            print("❌ Cannot start monitoring: Permission not granted")
            return
        }
        
        guard !isMonitoring else {
            print("⚠️ Monitoring already active")
            return
        }
        
        isMonitoring = true
        print("🚀 Starting 24/7 app usage monitoring...")
        
        // Start monitoring timer (check every 5 seconds)
        monitoringTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.checkAndLogAppUsage()
        }
        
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
        
        // Simulate getting current app (in production, use actual iOS APIs)
        let newAppName = simulateCurrentAppName()
        let newAppBundleId = simulateCurrentAppBundleId()
        
        // If app changed, end previous session and start new one
        if newAppBundleId != currentAppBundleId {
            endCurrentSession()
            currentAppName = newAppName
            currentAppBundleId = newAppBundleId
            startNewSession()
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
        print("▶️ Started session for: \(currentAppName)")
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
        
        // Determine if app is productive (in production, check against productive-apps.json)
        let isProductive = isAppProductive(bundleId: currentAppBundleId)
        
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
            
            // In production, trigger cloud sync here
            // syncSessionToFirebase(session) { success in
            //     if success {
            //         LocalJSONStaging.shared.removeStagedFile(at: filePath)
            //     }
            // }
        }
        
        // Update published properties
        DispatchQueue.main.async { [weak self] in
            self?.currentSession = nil
            self?.todaySessions.append(session)
        }
        
        sessionStartTime = nil
        print("⏹️ Ended session for: \(currentAppName) (Duration: \(Int(duration))s)")
    }
    
    // MARK: - Helper Methods
    
    /// Simulate getting current app name (replace with actual iOS API in production)
    private func simulateCurrentAppName() -> String {
        // Simulate app switching
        let apps = ["Safari", "Messages", "Mail", "Notes", "Calendar", "Instagram", "Twitter", "YouTube"]
        return apps.randomElement() ?? "Unknown"
    }
    
    /// Simulate getting current app bundle ID (replace with actual iOS API in production)
    private func simulateCurrentAppBundleId() -> String {
        let bundleIds = [
            "com.apple.Safari",
            "com.apple.MobileSMS",
            "com.apple.mobilemail",
            "com.apple.mobilenotes",
            "com.apple.mobilecal",
            "com.burbn.instagram",
            "com.atebits.Tweetie2",
            "com.google.ios.youtube"
        ]
        return bundleIds.randomElement() ?? "unknown"
    }
    
    /// Check if app is productive based on bundle ID
    private func isAppProductive(bundleId: String) -> Bool {
        // In production, load from productive-apps.json
        let productiveApps = [
            "com.apple.Safari",
            "com.apple.MobileSMS",
            "com.apple.mobilemail",
            "com.apple.mobilenotes",
            "com.apple.mobilecal"
        ]
        return productiveApps.contains(bundleId)
    }
    
    /// Set user ID (typically from Firebase Auth)
    func setUserId(_ id: String) {
        userId = id
    }
    
    deinit {
        if let observer = screenObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }
}

