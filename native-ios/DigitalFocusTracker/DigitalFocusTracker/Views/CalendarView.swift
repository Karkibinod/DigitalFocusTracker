import SwiftUI
import Combine

/// 24-Hour Calendar View matching desktop version - shows real-time app usage
struct CalendarView: View {
    let sessions: [AppSession]
    let currentSession: AppSession? // Current active session for real-time display
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("24-Hour Activity Calendar")
                        .font(.system(size: 20, weight: .semibold))
                    
                    Spacer()
                    
                    // Real-time indicator
                    if currentSession != nil {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 6, height: 6)
                            Text("LIVE")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.green)
                        }
                    }
                }
                
                // Show current active session
                if let current = currentSession {
                    LiveSessionView(session: current)
                        .padding(.bottom, 4)
                }
                
                // Legend
                HStack(spacing: 16) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 16, height: 16)
                        Text("Productive")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 16, height: 16)
                        Text("Unproductive")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            // Hour blocks
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(0..<24) { hour in
                        HourBlockView(
                            hour: hour,
                            sessions: sessions,
                            currentSession: currentSession
                        )
                    }
                }
            }
        }
        .padding()
    }
}

/// Individual hour block component - shows real-time updates
struct HourBlockView: View {
    let hour: Int
    let sessions: [AppSession]
    let currentSession: AppSession?
    
    // Timer for real-time updates
    @State private var currentTime = Date()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    private var hourData: HourData {
        calculateHourData()
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Hour label
            Text(formatHour(hour))
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary)
                .frame(width: 80, alignment: .leading)
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.systemGray5))
                        .frame(height: 24)
                    
                    // Productive segment
                    if hourData.productiveMinutes > 0 {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.green)
                            .frame(
                                width: geometry.size.width * (hourData.productivePercent / 100),
                                height: 24
                            )
                    }
                    
                    // Unproductive segment
                    if hourData.unproductiveMinutes > 0 {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.red)
                            .frame(
                                width: geometry.size.width * (hourData.unproductivePercent / 100),
                                height: 24
                            )
                            .offset(x: geometry.size.width * (hourData.productivePercent / 100))
                    }
                }
            }
            .frame(height: 24)
            
            // Stats
            if hourData.totalMinutes > 0 {
                HStack(spacing: 8) {
                    if hourData.productiveMinutes > 0 {
                        Text("\(Int(hourData.productiveMinutes))m")
                            .font(.system(size: 12))
                            .foregroundColor(.green)
                    }
                    if hourData.unproductiveMinutes > 0 {
                        Text("\(Int(hourData.unproductiveMinutes))m")
                            .font(.system(size: 12))
                            .foregroundColor(.red)
                    }
                }
                .frame(width: 80, alignment: .trailing)
            } else {
                Spacer()
                    .frame(width: 80)
            }
        }
        .padding(.vertical, 4)
        .onReceive(timer) { _ in
            // Update every second for real-time display
            currentTime = Date()
        }
    }
    
    private struct HourData {
        let productiveMinutes: Double
        let unproductiveMinutes: Double
        let totalMinutes: Double
        let productivePercent: Double
        let unproductivePercent: Double
    }
    
    private func calculateHourData() -> HourData {
        let hourStart = hour * 60 // minutes from midnight
        let hourEnd = (hour + 1) * 60
        
        var productiveMinutes: Double = 0
        var unproductiveMinutes: Double = 0
        
        // Process completed sessions
        for session in sessions {
            let sessionStart = getMinutesFromMidnight(session.startTime)
            let sessionEnd = getMinutesFromMidnight(session.endTime)
            
            // Check if session overlaps with this hour
            guard sessionStart < hourEnd && sessionEnd > hourStart else {
                continue
            }
            
            // Calculate overlap
            let overlapStart = max(sessionStart, hourStart)
            let overlapEnd = min(sessionEnd, hourEnd)
            let overlapMinutes = max(0.0, Double(overlapEnd - overlapStart))
            
            if session.isProductive {
                productiveMinutes += overlapMinutes
            } else {
                unproductiveMinutes += overlapMinutes
            }
        }
        
        // Include current active session for real-time display
        if let current = currentSession {
            let sessionStart = getMinutesFromMidnight(current.startTime)
            let sessionEnd = getMinutesFromMidnight(current.endTime) // This updates in real-time
            
            // Check if current session overlaps with this hour
            if sessionStart < hourEnd && sessionEnd > hourStart {
                let overlapStart = max(sessionStart, hourStart)
                let overlapEnd = min(sessionEnd, hourEnd)
                let overlapMinutes = max(0.0, Double(overlapEnd - overlapStart))
                
                if current.isProductive {
                    productiveMinutes += overlapMinutes
                } else {
                    unproductiveMinutes += overlapMinutes
                }
            }
        }
        
        let totalMinutes = productiveMinutes + unproductiveMinutes
        let maxMinutes: Double = 60.0
        
        return HourData(
            productiveMinutes: productiveMinutes,
            unproductiveMinutes: unproductiveMinutes,
            totalMinutes: totalMinutes,
            productivePercent: (productiveMinutes / maxMinutes) * 100,
            unproductivePercent: (unproductiveMinutes / maxMinutes) * 100
        )
    }
    
    private func getMinutesFromMidnight(_ date: Date) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return (components.hour ?? 0) * 60 + (components.minute ?? 0)
    }
    
    private func formatHour(_ hour: Int) -> String {
        let period = hour >= 12 ? "PM" : "AM"
        let displayHour = hour == 0 ? 12 : hour > 12 ? hour - 12 : hour
        return String(format: "%d:00 %@", displayHour, period)
    }
}

