import SwiftUI

/// Main UI for testing native monitoring functions
struct ContentView: View {
    @StateObject private var monitorService = AppMonitorService.shared
    @State private var showingPermissionAlert = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text("Digital Focus Tracker")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Native iOS Monitor")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 40)
                
                Spacer()
                
                // Permission Status
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: monitorService.hasPermission ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundColor(monitorService.hasPermission ? .green : .red)
                        Text(monitorService.hasPermission ? "Permission Granted" : "Permission Required")
                            .font(.headline)
                    }
                    
                    if !monitorService.hasPermission {
                        Button(action: {
                            requestPermission()
                        }) {
                            Text("Request Permission")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.blue)
                                .cornerRadius(10)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Monitoring Status
                VStack(spacing: 12) {
                    HStack {
                        Circle()
                            .fill(monitorService.isMonitoring ? Color.green : Color.gray)
                            .frame(width: 12, height: 12)
                        Text(monitorService.isMonitoring ? "Monitoring Active" : "Monitoring Inactive")
                            .font(.headline)
                    }
                    
                    if monitorService.hasPermission {
                        Button(action: {
                            if monitorService.isMonitoring {
                                monitorService.stopMonitoring()
                            } else {
                                monitorService.startMonitoring()
                            }
                        }) {
                            Text(monitorService.isMonitoring ? "Stop Monitoring" : "Start Monitoring")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(monitorService.isMonitoring ? Color.red : Color.green)
                                .cornerRadius(10)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Current Session Info
                if let session = monitorService.currentSession {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Current Session")
                            .font(.headline)
                        Text("App: \(session.appName)")
                        Text("Duration: \(Int(session.duration))s")
                        Text("Type: \(session.isProductive ? "Productive" : "Unproductive")")
                            .foregroundColor(session.isProductive ? .green : .red)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                
                // Today's Sessions Count
                VStack(alignment: .leading, spacing: 8) {
                    Text("Today's Sessions")
                        .font(.headline)
                    Text("\(monitorService.todaySessions.count) sessions logged")
                    Text("Staged Files: \(LocalJSONStaging.shared.getStagedFileCount())")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                Spacer()
            }
            .padding()
            .navigationBarHidden(true)
        }
    }
    
    private func requestPermission() {
        monitorService.requestMonitoringPermission { granted in
            if granted {
                showingPermissionAlert = true
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

