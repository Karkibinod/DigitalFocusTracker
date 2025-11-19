import SwiftUI

/// Permission request view - asks user for permission to track app usage
struct PermissionRequestView: View {
    @ObservedObject var monitorService: AppMonitorService
    @State private var showingPermissionAlert = false
    @State private var permissionDenied = false
    
    var onPermissionGranted: () -> Void
    
    var body: some View {
        ZStack {
            // Background
            Color(.systemBackground)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Icon
                    Image(systemName: "eye.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                        .padding(.top, 60)
                    
                    // Title
                    Text("App Usage Tracking")
                        .font(.system(size: 32, weight: .bold))
                        .multilineTextAlignment(.center)
                    
                    // Description
                    VStack(spacing: 16) {
                        Text("To monitor your productivity, we track ALL apps you open: YouTube, Messages, Maps, Calculator, Safari, and every other app.")
                            .font(.system(size: 18))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            PermissionFeatureRow(
                                icon: "app.badge.checkmark",
                                title: "Track All Apps",
                                description: "Monitor YouTube, Messages, Maps, Calculator, Safari, and all other apps"
                            )
                            
                            PermissionFeatureRow(
                                icon: "clock.fill",
                                title: "Real-Time Tracking",
                                description: "See exactly when apps open and close, track duration for each app"
                            )
                            
                            PermissionFeatureRow(
                                icon: "chart.bar.fill",
                                title: "Productivity Insights",
                                description: "Understand your productive vs unproductive time across all apps"
                            )
                            
                            PermissionFeatureRow(
                                icon: "calendar",
                                title: "24/7 Monitoring",
                                description: "Continuous tracking of all apps even when this app is in background"
                            )
                        }
                        .padding(.horizontal)
                    }
                    
                    // Privacy Note
                    VStack(spacing: 8) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.green)
                        
                        Text("Your Privacy Matters")
                            .font(.system(size: 16, weight: .semibold))
                        
                        Text("All data is stored locally on your device. We never share your app usage data.")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    
                    Spacer(minLength: 20)
                    
                    // Permission Button
                    Button(action: requestPermission) {
                        HStack {
                            Image(systemName: "checkmark.shield.fill")
                            Text("Grant Permission")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    // Skip/Demo Mode Button
                    Button(action: {
                        // Use demo mode without permission
                        monitorService.enableDemoMode()
                        onPermissionGranted()
                    }) {
                        Text("Try Demo Mode Instead")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 40)
                    
                    if permissionDenied {
                        Text("Permission denied. You can enable it later in Settings.")
                            .font(.system(size: 14))
                            .foregroundColor(.red)
                            .padding(.horizontal)
                            .padding(.bottom, 20)
                    }
                }
                .padding()
            }
        }
        .alert("Permission Required", isPresented: $showingPermissionAlert) {
            Button("Settings") {
                if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsUrl)
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Please grant permission in Settings to track app usage.")
        }
    }
    
    private func requestPermission() {
        monitorService.requestMonitoringPermission { granted in
            if granted {
                onPermissionGranted()
            } else {
                permissionDenied = true
                showingPermissionAlert = true
            }
        }
    }
}

/// Feature row in permission view
struct PermissionFeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.blue)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

