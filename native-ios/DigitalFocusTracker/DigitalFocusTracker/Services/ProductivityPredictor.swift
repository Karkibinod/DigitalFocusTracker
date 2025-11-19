import Foundation

/// Predicts productivity percentage based on app usage patterns
class ProductivityPredictor {
    static let shared = ProductivityPredictor()
    
    private init() {}
    
    /// Calculate productivity percentage for a given time period
    /// - Parameters:
    ///   - sessions: Array of app sessions
    ///   - timeRange: Optional time range (if nil, uses all sessions)
    /// - Returns: Productivity percentage (0-100)
    func calculateProductivityPercentage(sessions: [AppSession], timeRange: (start: Date, end: Date)? = nil) -> Int {
        guard !sessions.isEmpty else {
            return 0
        }
        
        // Filter sessions by time range if provided
        let filteredSessions = if let range = timeRange {
            sessions.filter { session in
                session.startTime >= range.start && session.endTime <= range.end
            }
        } else {
            sessions
        }
        
        guard !filteredSessions.isEmpty else {
            return 0
        }
        
        // Calculate total time
        let totalTime = filteredSessions.reduce(0.0) { $0 + $1.duration }
        
        // Calculate productive time
        let productiveTime = filteredSessions
            .filter { $0.isProductive }
            .reduce(0.0) { $0 + $1.duration }
        
        // Calculate percentage
        guard totalTime > 0 else {
            return 0
        }
        
        let percentage = (productiveTime / totalTime) * 100
        return Int(round(percentage))
    }
    
    /// Predict productivity for today based on current usage patterns
    func predictTodayProductivity(sessions: [AppSession]) -> Int {
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        
        // Get today's sessions
        let todaySessions = sessions.filter { session in
            session.startTime >= startOfDay
        }
        
        // Calculate current productivity
        let currentProductivity = calculateProductivityPercentage(sessions: todaySessions)
        
        // If we have enough data (at least 2 hours), use current rate
        let todayTotalTime = todaySessions.reduce(0.0) { $0 + $1.duration }
        let hoursTracked = todayTotalTime / 3600.0
        
        if hoursTracked >= 2.0 {
            // We have enough data to predict based on current patterns
            return currentProductivity
        } else {
            // Use historical average for prediction
            return predictBasedOnHistory(sessions: sessions, currentProductivity: currentProductivity)
        }
    }
    
    /// Predict based on historical patterns
    private func predictBasedOnHistory(sessions: [AppSession], currentProductivity: Int) -> Int {
        let calendar = Calendar.current
        let now = Date()
        
        // Get last 7 days of data
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        let historicalSessions = sessions.filter { session in
            session.startTime >= sevenDaysAgo
        }
        
        // Calculate average productivity for similar hours
        let currentHour = calendar.component(.hour, from: now)
        let hourSessions = historicalSessions.filter { session in
            let sessionHour = calendar.component(.hour, from: session.startTime)
            return abs(sessionHour - currentHour) <= 1 // Within 1 hour
        }
        
        let historicalProductivity = calculateProductivityPercentage(sessions: hourSessions)
        
        // Weight current vs historical (70% current, 30% historical if we have little data)
        if hourSessions.isEmpty {
            return currentProductivity
        } else {
            return Int(Double(currentProductivity) * 0.7 + Double(historicalProductivity) * 0.3)
        }
    }
    
    /// Get productivity breakdown by category
    func getProductivityBreakdown(sessions: [AppSession]) -> (productive: TimeInterval, unproductive: TimeInterval, total: TimeInterval) {
        let productiveTime = sessions
            .filter { $0.isProductive }
            .reduce(0.0) { $0 + $1.duration }
        
        let unproductiveTime = sessions
            .filter { !$0.isProductive }
            .reduce(0.0) { $0 + $1.duration }
        
        let totalTime = productiveTime + unproductiveTime
        
        return (productiveTime, unproductiveTime, totalTime)
    }
    
    /// Get top apps by usage time
    func getTopApps(sessions: [AppSession], limit: Int = 10, productiveOnly: Bool? = nil) -> [(appName: String, duration: TimeInterval, isProductive: Bool)] {
        var appUsage: [String: (duration: TimeInterval, isProductive: Bool)] = [:]
        
        for session in sessions {
            // Filter by productivity if specified
            if let productiveOnly = productiveOnly, session.isProductive != productiveOnly {
                continue
            }
            
            if let existing = appUsage[session.appBundleId] {
                appUsage[session.appBundleId] = (
                    duration: existing.duration + session.duration,
                    isProductive: session.isProductive
                )
            } else {
                appUsage[session.appBundleId] = (
                    duration: session.duration,
                    isProductive: session.isProductive
                )
            }
        }
        
        return appUsage
            .sorted { $0.value.duration > $1.value.duration }
            .prefix(limit)
            .map { (appName: getAppName(for: $0.key), duration: $0.value.duration, isProductive: $0.value.isProductive) }
    }
    
    private func getAppName(for bundleId: String) -> String {
        // Try to get from productive apps config first
        if let appInfo = AppProductivityConfig.shared.getAppInfo(bundleId: bundleId) {
            return appInfo.appName
        }
        return bundleId.components(separatedBy: ".").last?.capitalized ?? bundleId
    }
}

