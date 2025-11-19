import SwiftUI

/// Main dashboard view matching desktop version
struct DashboardView: View {
    @StateObject private var monitorService = AppMonitorService.shared
    @State private var activeTab: ReportTab = .daily
    @State private var showingPermissionAlert = false
    var onLogout: (() -> Void)? = nil
    
    enum ReportTab: String, CaseIterable {
        case daily = "Daily Report"
        case weekly = "Weekly Report"
        case monthly = "Monthly Report"
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 0) {
                    HStack {
                        Text("Digital Focus Tracker")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        // Monitoring status and logout
                        HStack(spacing: 16) {
                            // Monitoring status indicator
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(monitorService.isMonitoring ? Color.green : Color.gray)
                                    .frame(width: 8, height: 8)
                                Text(monitorService.isMonitoring ? "Monitoring" : "Inactive")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                            
                            // Logout button
                            Button(action: {
                                monitorService.stopMonitoring()
                                onLogout?()
                            }) {
                                Text("Logout")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(Color.red)
                                    .cornerRadius(8)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(Color(.systemBackground))
                    
                    Divider()
                }
                
                // Tabs
                HStack(spacing: 0) {
                    ForEach(ReportTab.allCases, id: \.self) { tab in
                        Button(action: {
                            activeTab = tab
                        }) {
                            VStack(spacing: 0) {
                                Text(tab.rawValue)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(activeTab == tab ? .blue : .secondary)
                                    .padding(.vertical, 12)
                                
                                if activeTab == tab {
                                    Rectangle()
                                        .fill(Color.blue)
                                        .frame(height: 2)
                                } else {
                                    Rectangle()
                                        .fill(Color.clear)
                                        .frame(height: 2)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .background(Color(.systemBackground))
                
                Divider()
                
                // Content
                ScrollView {
                    VStack(spacing: 20) {
                        if activeTab == .daily {
                            DailyReportView()
                        } else if activeTab == .weekly {
                            WeeklyReportView()
                        } else {
                            MonthlyReportView()
                        }
                    }
                    .padding()
                }
                .background(Color(.systemGray6))
            }
            .navigationBarHidden(true)
        }
    }
}

/// Daily Report View
struct DailyReportView: View {
    @StateObject private var monitorService = AppMonitorService.shared
    
    private var dailyStats: (productiveTime: Int, unproductiveTime: Int, productivityScore: Int, sessionCount: Int) {
        let productiveSessions = monitorService.todaySessions.filter { $0.isProductive }
        let unproductiveSessions = monitorService.todaySessions.filter { !$0.isProductive }
        
        let productiveTime = productiveSessions.reduce(0.0) { $0 + $1.duration } / 60.0
        let unproductiveTime = unproductiveSessions.reduce(0.0) { $0 + $1.duration } / 60.0
        let totalTime = productiveTime + unproductiveTime
        let productivityScore = totalTime > 0 ? Int((productiveTime / totalTime) * 100) : 0
        
        return (
            productiveTime: Int(productiveTime),
            unproductiveTime: Int(unproductiveTime),
            productivityScore: productivityScore,
            sessionCount: monitorService.todaySessions.count
        )
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Summary Cards
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    HeaderCard(
                        title: "Productive Time",
                        value: "\(dailyStats.productiveTime) min",
                        subtitle: "Today",
                        icon: "✅",
                        color: .green
                    )
                    
                    HeaderCard(
                        title: "Unproductive Time",
                        value: "\(dailyStats.unproductiveTime) min",
                        subtitle: "Today",
                        icon: "❌",
                        color: .red
                    )
                }
                
                HStack(spacing: 12) {
                    HeaderCard(
                        title: "Productivity Score",
                        value: "\(monitorService.currentProductivity)%",
                        subtitle: monitorService.predictedProductivity > 0 ? "Predicted: \(monitorService.predictedProductivity)%" : "Today",
                        icon: "📊",
                        color: .blue
                    )
                    
                    HeaderCard(
                        title: "Total Sessions",
                        value: "\(dailyStats.sessionCount)",
                        subtitle: "Today",
                        icon: "📱",
                        color: .purple
                    )
                }
            }
            
            // 24-Hour Calendar with real-time updates
            VStack {
                CalendarView(
                    sessions: monitorService.todaySessions,
                    currentSession: monitorService.currentSession
                )
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
    }
}

/// Weekly Report View
struct WeeklyReportView: View {
    @StateObject private var monitorService = AppMonitorService.shared
    
    private var weeklyStats: (productiveTime: Int, goalProgress: Int, daysTracked: Int) {
        // In production, load last 7 days of data
        let dailyProductive = monitorService.todaySessions
            .filter { $0.isProductive }
            .reduce(0.0) { $0 + $1.duration } / 60.0
        
        return (
            productiveTime: Int(dailyProductive * 7), // estimate
            goalProgress: 75, // placeholder
            daysTracked: 1
        )
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Weekly Goal Progress")
                .font(.system(size: 24, weight: .bold))
            
            VStack(spacing: 12) {
                HeaderCard(
                    title: "Weekly Productive Time",
                    value: "\(weeklyStats.productiveTime) min",
                    subtitle: "\(weeklyStats.daysTracked) days tracked",
                    icon: "📅",
                    color: .blue
                )
                
                HeaderCard(
                    title: "Goal Progress",
                    value: "\(weeklyStats.goalProgress)%",
                    subtitle: "This week",
                    icon: "🎯",
                    color: .green
                )
                
                HeaderCard(
                    title: "Days Active",
                    value: "\(weeklyStats.daysTracked)",
                    subtitle: "Out of 7 days",
                    icon: "📊",
                    color: .purple
                )
            }
            
            Text("Weekly report aggregates data from the last 7 days. In production, this would load actual weekly data from Firestore.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray5))
                .cornerRadius(8)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

/// Monthly Report View
struct MonthlyReportView: View {
    @StateObject private var monitorService = AppMonitorService.shared
    
    private var monthlyStats: (productiveTime: Int, goalProgress: Int, daysTracked: Int) {
        // In production, load current month's data
        let dailyProductive = monitorService.todaySessions
            .filter { $0.isProductive }
            .reduce(0.0) { $0 + $1.duration } / 60.0
        
        return (
            productiveTime: Int(dailyProductive * 30), // estimate
            goalProgress: 68, // placeholder
            daysTracked: 1
        )
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Monthly Goal Progress")
                .font(.system(size: 24, weight: .bold))
            
            VStack(spacing: 12) {
                HeaderCard(
                    title: "Monthly Productive Time",
                    value: "\(monthlyStats.productiveTime) min",
                    subtitle: "\(monthlyStats.daysTracked) days tracked",
                    icon: "📅",
                    color: .blue
                )
                
                HeaderCard(
                    title: "Goal Progress",
                    value: "\(monthlyStats.goalProgress)%",
                    subtitle: "This month",
                    icon: "🎯",
                    color: .green
                )
                
                HeaderCard(
                    title: "Days Active",
                    value: "\(monthlyStats.daysTracked)",
                    subtitle: "This month",
                    icon: "📊",
                    color: .purple
                )
            }
            
            Text("Monthly report aggregates data from the current month. In production, this would load actual monthly data from Firestore.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray5))
                .cornerRadius(8)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

