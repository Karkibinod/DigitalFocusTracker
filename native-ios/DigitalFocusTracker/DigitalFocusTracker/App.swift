import SwiftUI
import BackgroundTasks
import UIKit
#if canImport(FirebaseCore)
import FirebaseCore
#endif

@main
struct DigitalFocusTrackerApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    init() {
        // Register background task identifiers
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "com.digitalfocustracker.app.monitoring",
            using: nil
        ) { task in
            Self.handleBackgroundMonitoring(task: task as! BGProcessingTask)
        }
        
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "com.digitalfocustracker.app.sync",
            using: nil
        ) { task in
            Self.handleBackgroundSync(task: task as! BGAppRefreshTask)
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    // Schedule background tasks when app appears
                    Self.scheduleBackgroundTasks()
                }
        }
    }
    
    // MARK: - Background Task Handlers
    
    private static func handleBackgroundMonitoring(task: BGProcessingTask) {
        print("🔄 Background monitoring task started")
        
        // Schedule next background task
        scheduleBackgroundTasks()
        
        // Continue monitoring in background
        let monitorService = AppMonitorService.shared
        if monitorService.isMonitoring {
            // Perform monitoring check
            monitorService.performBackgroundCheck()
        }
        
        task.expirationHandler = {
            print("⏰ Background monitoring task expired")
            task.setTaskCompleted(success: false)
        }
        
        // Complete task after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 25) {
            task.setTaskCompleted(success: true)
        }
    }
    
    private static func handleBackgroundSync(task: BGAppRefreshTask) {
        print("🔄 Background sync task started")
        
        // Schedule next background task
        scheduleBackgroundTasks()
        
        // Sync staged data to Firebase
        let stagedCollections = LocalJSONStaging.shared.loadStagedCollections()
        print("📤 Syncing \(stagedCollections.count) staged collections")
        
        // In production, sync to Firebase here
        // For now, just log
        for collection in stagedCollections {
            print("📦 Collection: \(collection.date) - \(collection.sessions.count) sessions")
        }
        
        task.expirationHandler = {
            print("⏰ Background sync task expired")
            task.setTaskCompleted(success: false)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 25) {
            task.setTaskCompleted(success: true)
        }
    }
    
    // MARK: - Background Task Scheduling
    
    static func scheduleBackgroundTasks() {
        // Schedule monitoring task
        let monitoringRequest = BGProcessingTaskRequest(identifier: "com.digitalfocustracker.app.monitoring")
        monitoringRequest.requiresNetworkConnectivity = false
        monitoringRequest.requiresExternalPower = false
        monitoringRequest.earliestBeginDate = Date(timeIntervalSinceNow: 5 * 60) // 5 minutes
        
        do {
            try BGTaskScheduler.shared.submit(monitoringRequest)
            print("✅ Scheduled background monitoring task")
        } catch {
            print("❌ Failed to schedule background monitoring: \(error)")
        }
        
        // Schedule sync task
        let syncRequest = BGAppRefreshTaskRequest(identifier: "com.digitalfocustracker.app.sync")
        syncRequest.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60) // 15 minutes
        
        do {
            try BGTaskScheduler.shared.submit(syncRequest)
            print("✅ Scheduled background sync task")
        } catch {
            print("❌ Failed to schedule background sync: \(error)")
        }
    }
}

// MARK: - App Delegate

class AppDelegate: NSObject, UIApplicationDelegate {
    var window: UIWindow?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Configure Firebase if available
        #if canImport(FirebaseCore)
        FirebaseApp.configure()
        #else
        print("ℹ️ FirebaseCore not available; skipping Firebase configuration.")
        #endif
        
        // Request background refresh permission
        UIApplication.shared.setMinimumBackgroundFetchInterval(UIApplication.backgroundFetchIntervalMinimum)
        
        // Schedule initial background tasks
        DigitalFocusTrackerApp.scheduleBackgroundTasks()
        
        return true
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        print("📱 App entered background - monitoring continues")
        // Ensure monitoring continues
        let monitorService = AppMonitorService.shared
        if monitorService.isMonitoring {
            monitorService.handleAppBackgrounded()
        }
        
        // Schedule background tasks
        DigitalFocusTrackerApp.scheduleBackgroundTasks()
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        print("📱 App entering foreground")
        let monitorService = AppMonitorService.shared
        if monitorService.isMonitoring {
            monitorService.handleAppForegrounded()
        }
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        print("📱 App terminating - saving state")
        let monitorService = AppMonitorService.shared
        monitorService.saveState()
    }
}
