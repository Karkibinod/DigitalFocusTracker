import Foundation
import UIKit

/**
 * ProductivityAppLogic.swift
 * 
 * Core productivity monitoring logic incorporating:
 * - Screen-On monitoring condition enforcement
 * - JSON staging logic for local data persistence
 * - Permission flow simulation
 * 
 * This file consolidates the core monitoring functionality.
 * The detailed implementation is split across:
 * - AppMonitorService.swift (main service class)
 * - AppSession.swift (data models)
 * - LocalJSONStaging.swift (JSON staging utilities)
 */

/// Main productivity app monitoring logic
/// This class handles all core monitoring functionality with screen-on condition enforcement
class ProductivityAppLogic {
    
    // MARK: - Core Monitoring Service Reference
    
    /// Access to the main monitoring service
    /// All monitoring logic is handled by AppMonitorService
    static let monitorService = AppMonitorService.shared
    
    // MARK: - Permission Flow
    
    /// Request monitoring permission from user
    /// This simulates the iOS permission request flow
    /// In production, this would trigger actual iOS permission dialogs
    static func requestMonitoringPermission(completion: @escaping (Bool) -> Void) {
        monitorService.requestMonitoringPermission(completion: completion)
    }
    
    // MARK: - Monitoring Control
    
    /// Start 24/7 monitoring with screen-on condition enforcement
    /// Sessions are ONLY logged when the screen is ON and active
    static func startMonitoring() {
        monitorService.startMonitoring()
    }
    
    /// Stop monitoring
    static func stopMonitoring() {
        monitorService.stopMonitoring()
    }
    
    // MARK: - Screen State Management
    
    /// Check if screen is currently active (ON and unlocked)
    /// This is critical for the screen-on monitoring condition
    static var isScreenActive: Bool {
        // The actual implementation is in AppMonitorService
        // which checks: isScreenOn && UIApplication.shared.applicationState == .active
        return UIApplication.shared.applicationState == .active
    }
    
    // MARK: - Session Management
    
    /// Get current active session (if any)
    static var currentSession: AppSession? {
        return monitorService.currentSession
    }
    
    /// Get all sessions logged today
    static var todaySessions: [AppSession] {
        return monitorService.todaySessions
    }
    
    // MARK: - Data Staging
    
    /// Save session to local JSON staging
    /// This is called automatically by AppMonitorService when a session ends
    /// The session is saved to local JSON before cloud synchronization
    static func saveSessionToStaging(_ session: AppSession) -> String? {
        return LocalJSONStaging.shared.saveSession(session)
    }
    
    /// Save session collection to local JSON staging
    static func saveCollectionToStaging(_ collection: AppSessionCollection) -> String? {
        return LocalJSONStaging.shared.saveSessionCollection(collection)
    }
    
    /// Get count of staged files waiting for cloud sync
    static func getStagedFileCount() -> Int {
        return LocalJSONStaging.shared.getStagedFileCount()
    }
    
    /// Load all staged session collections
    static func loadStagedCollections() -> [AppSessionCollection] {
        return LocalJSONStaging.shared.loadStagedCollections()
    }
    
    // MARK: - Monitoring State
    
    /// Check if monitoring is currently active
    static var isMonitoring: Bool {
        return monitorService.isMonitoring
    }
    
    /// Check if permission has been granted
    static var hasPermission: Bool {
        return monitorService.hasPermission
    }
    
    // MARK: - User Management
    
    /// Set user ID for session tracking
    /// Typically called after Firebase authentication
    static func setUserId(_ userId: String) {
        monitorService.setUserId(userId)
    }
}

/**
 * Key Implementation Notes:
 * 
 * 1. SCREEN-ON MONITORING CONDITION:
 *    - Sessions are ONLY logged when screen is ON and app is active
 *    - When screen turns OFF, current session ends and logging pauses
 *    - When screen turns ON again, monitoring resumes
 *    - Implementation: AppMonitorService.handleScreenOff() and handleScreenOn()
 * 
 * 2. JSON STAGING LOGIC:
 *    - Every session is saved to local JSON file immediately
 *    - Files stored in: Documents/AppSessionsStaging/
 *    - Format: session_{id}_{timestamp}.json
 *    - Implementation: LocalJSONStaging.saveSession()
 * 
 * 3. PERMISSION FLOW:
 *    - requestMonitoringPermission() simulates iOS permission request
 *    - In production, this would trigger actual permission dialogs
 *    - Monitoring cannot start without permission
 *    - Implementation: AppMonitorService.requestMonitoringPermission()
 * 
 * 4. 24/7 MONITORING:
 *    - Monitoring runs continuously when started
 *    - Timer checks current app every 5 seconds
 *    - Only logs when screen is active (enforced condition)
 *    - Implementation: AppMonitorService.startMonitoring()
 */

