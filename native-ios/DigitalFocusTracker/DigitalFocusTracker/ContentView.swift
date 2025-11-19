import SwiftUI

/// Main UI matching desktop version - handles authentication, permission, and dashboard
struct ContentView: View {
    @StateObject private var monitorService = AppMonitorService.shared
    @State private var isAuthenticated: Bool = false
    @State private var hasPermission: Bool = false
    @State private var userId: String? = nil
    @State private var isLoading: Bool = true
    
    var body: some View {
        Group {
            if isLoading {
                // Loading screen
                ZStack {
                    Color(.systemBackground)
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Loading...")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                }
            } else if !isAuthenticated {
                // Authentication screen
                AuthView { userId in
                    self.userId = userId
                    self.isAuthenticated = true
                    monitorService.setUserId(userId)
                    
                    // Check if permission already granted
                    if !monitorService.hasPermission {
                        hasPermission = false
                    } else {
                        hasPermission = true
                    }
                }
            } else if !hasPermission && !monitorService.hasPermission {
                // Permission request screen
                PermissionRequestView(monitorService: monitorService) {
                    // Permission granted or demo mode enabled
                    hasPermission = true
                    monitorService.startMonitoring()
                }
            } else {
                // Dashboard screen
                DashboardView {
                    // Logout handler
                    isAuthenticated = false
                    hasPermission = false
                    userId = nil
                    monitorService.stopMonitoring()
                    monitorService.isDemoMode = false
                }
            }
        }
        .onAppear {
            // Restore monitoring state
            monitorService.restoreState()
            
            // Check permission state
            hasPermission = monitorService.hasPermission || monitorService.isDemoMode
            
            // Check authentication state
            // In production, check Firebase Auth here
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isLoading = false
                // For now, show auth screen
                // In production, check if user is already logged in
            }
        }
        .onChange(of: monitorService.hasPermission) { newValue in
            hasPermission = newValue || monitorService.isDemoMode
        }
        .onChange(of: monitorService.isDemoMode) { newValue in
            if newValue {
                hasPermission = true
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
