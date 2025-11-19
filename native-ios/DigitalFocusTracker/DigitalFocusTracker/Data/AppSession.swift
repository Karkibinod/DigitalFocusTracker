import Foundation

/// Represents a single app usage session
struct AppSession: Codable, Identifiable {
    let id: String
    let appName: String
    let appBundleId: String
    let startTime: Date
    let endTime: Date
    let duration: TimeInterval
    let isProductive: Bool
    let userId: String
    
    /// Computed property for duration in seconds
    var durationSeconds: Int {
        return Int(duration)
    }
    
    /// Initialize a new app session
    init(id: String = UUID().uuidString,
         appName: String,
         appBundleId: String,
         startTime: Date,
         endTime: Date,
         isProductive: Bool,
         userId: String) {
        self.id = id
        self.appName = appName
        self.appBundleId = appBundleId
        self.startTime = startTime
        self.endTime = endTime
        self.duration = endTime.timeIntervalSince(startTime)
        self.isProductive = isProductive
        self.userId = userId
    }
}

/// Collection of app sessions for a specific time period
struct AppSessionCollection: Codable {
    let userId: String
    let date: String // ISO 8601 format
    let sessions: [AppSession]
    let totalProductiveTime: TimeInterval
    let totalUnproductiveTime: TimeInterval
    
    init(userId: String, date: Date, sessions: [AppSession]) {
        self.userId = userId
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        self.date = formatter.string(from: date)
        self.sessions = sessions
        self.totalProductiveTime = sessions.filter { $0.isProductive }.reduce(0) { $0 + $1.duration }
        self.totalUnproductiveTime = sessions.filter { !$0.isProductive }.reduce(0) { $0 + $1.duration }
    }
}

