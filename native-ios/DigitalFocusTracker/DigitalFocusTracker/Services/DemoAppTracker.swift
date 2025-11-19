import Foundation
import UIKit

/// Demo mode app tracker - simulates realistic app usage for demonstration
class DemoAppTracker {
    static let shared = DemoAppTracker()
    
    // Comprehensive list of apps to track - simulates tracking ALL user apps
    private let demoApps: [(name: String, bundleId: String, isProductive: Bool, avgDuration: TimeInterval)] = [
        // Productive Apps
        ("Safari", "com.apple.Safari", true, 180), // 3 min
        ("Messages", "com.apple.MobileSMS", true, 90), // 1.5 min
        ("Mail", "com.apple.mobilemail", true, 150), // 2.5 min
        ("Notes", "com.apple.mobilenotes", true, 120), // 2 min
        ("Calendar", "com.apple.mobilecal", true, 100), // 1.7 min
        ("Calculator", "com.apple.calculator", true, 60), // 1 min
        ("Maps", "com.apple.Maps", true, 200), // 3.3 min
        ("Gmail", "com.google.Gmail", true, 130), // 2.2 min
        ("Slack", "com.tinyspeck.slackmacgap", true, 150), // 2.5 min
        ("WhatsApp", "net.whatsapp.WhatsApp", true, 120), // 2 min
        ("Phone", "com.apple.mobilephone", true, 180), // 3 min
        ("Settings", "com.apple.Preferences", true, 90), // 1.5 min
        ("Files", "com.apple.DocumentsApp", true, 120), // 2 min
        ("Reminders", "com.apple.reminders", true, 100), // 1.7 min
        
        // Unproductive Apps
        ("YouTube", "com.google.ios.youtube", false, 300), // 5 min
        ("Instagram", "com.burbn.instagram", false, 240), // 4 min
        ("Twitter", "com.atebits.Tweetie2", false, 180), // 3 min
        ("Spotify", "com.spotify.client", false, 600), // 10 min
        ("TikTok", "com.tiktok.ios", false, 420), // 7 min
        ("Netflix", "com.netflix.Netflix", false, 900), // 15 min
        ("Facebook", "com.facebook.Facebook", false, 300), // 5 min
        ("Snapchat", "com.snapchat.snapchat", false, 180), // 3 min
        ("Games", "com.apple.gamecenter", false, 600), // 10 min
    ]
    
    private var currentAppIndex: Int = 0
    private var lastSwitchTime: Date = Date()
    private var sessionStartTime: Date?
    
    private init() {
        // Start with a productive app
        currentAppIndex = Int.random(in: 0..<5) // First 5 are productive
    }
    
    /// Get current app (simulates realistic app switching)
    func getCurrentApp() -> (name: String, bundleId: String, isProductive: Bool) {
        let now = Date()
        let timeSinceLastSwitch = now.timeIntervalSince(lastSwitchTime)
        let currentApp = demoApps[currentAppIndex]
        
        // Simulate app switching based on average duration
        // Apps switch more frequently during day, less at night
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: now)
        
        // Adjust switching frequency based on time of day
        var switchInterval = currentApp.avgDuration
        if hour >= 22 || hour < 7 {
            // Night time - less switching, longer sessions
            switchInterval *= 1.5
        } else if hour >= 12 && hour < 14 {
            // Lunch time - more social apps
            if !currentApp.isProductive {
                switchInterval *= 1.2
            }
        } else if hour >= 9 && hour < 17 {
            // Work hours - more productive apps
            if currentApp.isProductive {
                switchInterval *= 1.3
            } else {
                switchInterval *= 0.7 // Switch away from unproductive faster
            }
        }
        
        // Switch app if enough time has passed
        if timeSinceLastSwitch >= switchInterval {
            switchToNextApp()
            lastSwitchTime = now
        }
        
        return (name: currentApp.name, bundleId: currentApp.bundleId, isProductive: currentApp.isProductive)
    }
    
    /// Switch to next app (realistic patterns)
    private func switchToNextApp() {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: Date())
        
        // Realistic app switching logic
        if hour >= 9 && hour < 17 {
            // Work hours - 70% chance of productive app
            if Double.random(in: 0...1) < 0.7 {
                // Switch to productive app
                let productiveApps = demoApps.enumerated().filter { $0.element.isProductive }
                currentAppIndex = productiveApps[Int.random(in: 0..<productiveApps.count)].offset
            } else {
                // Switch to unproductive app
                let unproductiveApps = demoApps.enumerated().filter { !$0.element.isProductive }
                currentAppIndex = unproductiveApps[Int.random(in: 0..<unproductiveApps.count)].offset
            }
        } else if hour >= 19 && hour < 22 {
            // Evening - more social/entertainment
            if Double.random(in: 0...1) < 0.4 {
                // 40% chance of productive app
                let productiveApps = demoApps.enumerated().filter { $0.element.isProductive }
                currentAppIndex = productiveApps[Int.random(in: 0..<productiveApps.count)].offset
            } else {
                let unproductiveApps = demoApps.enumerated().filter { !$0.element.isProductive }
                currentAppIndex = unproductiveApps[Int.random(in: 0..<unproductiveApps.count)].offset
            }
        } else {
            // Night/early morning - random but weighted toward entertainment
            if Double.random(in: 0...1) < 0.3 {
                let productiveApps = demoApps.enumerated().filter { $0.element.isProductive }
                currentAppIndex = productiveApps[Int.random(in: 0..<productiveApps.count)].offset
            } else {
                let unproductiveApps = demoApps.enumerated().filter { !$0.element.isProductive }
                currentAppIndex = unproductiveApps[Int.random(in: 0..<unproductiveApps.count)].offset
            }
        }
        
        // Ensure we switch to a different app
        var attempts = 0
        let previousIndex = currentAppIndex
        while currentAppIndex == previousIndex && attempts < 10 {
            currentAppIndex = Int.random(in: 0..<demoApps.count)
            attempts += 1
        }
    }
    
    /// Reset demo tracker
    func reset() {
        currentAppIndex = Int.random(in: 0..<5) // Start with productive
        lastSwitchTime = Date()
    }
}

