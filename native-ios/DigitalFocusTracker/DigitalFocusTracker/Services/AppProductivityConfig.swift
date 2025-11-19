import Foundation

/// Manages app productivity configuration from JSON
class AppProductivityConfig {
    static let shared = AppProductivityConfig()
    
    struct AppInfo {
        let bundleId: String
        let appName: String
        let category: String
        let isProductive: Bool
    }
    
    private var productiveApps: [String: AppInfo] = [:]
    private var unproductiveApps: [String: AppInfo] = [:]
    
    private init() {
        loadProductivityConfig()
    }
    
    /// Load productivity configuration from JSON file
    private func loadProductivityConfig() {
        guard let configPath = Bundle.main.path(forResource: "productive-apps", ofType: "json") else {
            print("⚠️ productive-apps.json not found in bundle, using defaults")
            loadDefaultConfig()
            return
        }
        
        do {
            let configData = try Data(contentsOf: URL(fileURLWithPath: configPath))
            let config = try JSONDecoder().decode(ProductivityConfig.self, from: configData)
            
            // Load productive apps
            for app in config.productiveApps {
                let appInfo = AppInfo(
                    bundleId: app.bundleId,
                    appName: app.appName,
                    category: app.category,
                    isProductive: true
                )
                productiveApps[app.bundleId] = appInfo
            }
            
            // Load unproductive apps
            for app in config.unproductiveApps {
                let appInfo = AppInfo(
                    bundleId: app.bundleId,
                    appName: app.appName,
                    category: app.category,
                    isProductive: false
                )
                unproductiveApps[app.bundleId] = appInfo
            }
            
            print("✅ Loaded \(productiveApps.count) productive apps and \(unproductiveApps.count) unproductive apps")
        } catch {
            print("❌ Failed to load productivity config: \(error)")
            loadDefaultConfig()
        }
    }
    
    /// Load default configuration
    private func loadDefaultConfig() {
        let defaultProductiveApps = [
            ("com.apple.Safari", "Safari", "Productivity"),
            ("com.apple.MobileSMS", "Messages", "Communication"),
            ("com.apple.mobilemail", "Mail", "Productivity"),
            ("com.apple.mobilenotes", "Notes", "Productivity"),
            ("com.apple.mobilecal", "Calendar", "Productivity"),
            ("com.apple.mobilephone", "Phone", "Communication")
        ]
        
        for (bundleId, appName, category) in defaultProductiveApps {
            productiveApps[bundleId] = AppInfo(
                bundleId: bundleId,
                appName: appName,
                category: category,
                isProductive: true
            )
        }
    }
    
    /// Check if app is productive
    func isAppProductive(bundleId: String) -> Bool {
        if productiveApps[bundleId] != nil {
            return true
        }
        if unproductiveApps[bundleId] != nil {
            return false
        }
        // Default: unknown apps are considered unproductive
        return false
    }
    
    /// Get app info
    func getAppInfo(bundleId: String) -> AppInfo? {
        return productiveApps[bundleId] ?? unproductiveApps[bundleId]
    }
    
    /// Get app name from bundle ID
    func getAppName(bundleId: String) -> String {
        return getAppInfo(bundleId: bundleId)?.appName ?? bundleId.components(separatedBy: ".").last?.capitalized ?? bundleId
    }
}

// MARK: - JSON Decoding

private struct ProductivityConfig: Codable {
    let productiveApps: [AppConfig]
    let unproductiveApps: [AppConfig]
}

private struct AppConfig: Codable {
    let bundleId: String
    let appName: String
    let category: String
}

