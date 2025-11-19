import Foundation

/// Handles local JSON data staging before cloud synchronization
class LocalJSONStaging {
    static let shared = LocalJSONStaging()
    
    private let stagingDirectory: URL
    private let fileManager = FileManager.default
    
    private init() {
        // Create staging directory in app's documents folder
        let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        stagingDirectory = documentsPath.appendingPathComponent("AppSessionsStaging", isDirectory: true)
        
        // Create directory if it doesn't exist
        if !fileManager.fileExists(atPath: stagingDirectory.path) {
            try? fileManager.createDirectory(at: stagingDirectory, withIntermediateDirectories: true)
        }
    }
    
    /// Save a session collection to local JSON file for staging
    /// - Parameter collection: The AppSessionCollection to stage
    /// - Returns: The file path where data was saved, or nil if failed
    func saveSessionCollection(_ collection: AppSessionCollection) -> String? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        
        guard let jsonData = try? encoder.encode(collection) else {
            print("❌ Failed to encode session collection to JSON")
            return nil
        }
        
        // Create filename with timestamp and date
        let timestamp = Int(Date().timeIntervalSince1970)
        let filename = "sessions_\(collection.date)_\(timestamp).json"
        let fileURL = stagingDirectory.appendingPathComponent(filename)
        
        do {
            try jsonData.write(to: fileURL)
            print("✅ Staged session collection to: \(fileURL.path)")
            return fileURL.path
        } catch {
            print("❌ Failed to write JSON file: \(error.localizedDescription)")
            return nil
        }
    }
    
    /// Save a single session to local JSON file for staging
    /// - Parameter session: The AppSession to stage
    /// - Returns: The file path where data was saved, or nil if failed
    func saveSession(_ session: AppSession) -> String? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        
        guard let jsonData = try? encoder.encode(session) else {
            print("❌ Failed to encode session to JSON")
            return nil
        }
        
        let timestamp = Int(Date().timeIntervalSince1970)
        let filename = "session_\(session.id)_\(timestamp).json"
        let fileURL = stagingDirectory.appendingPathComponent(filename)
        
        do {
            try jsonData.write(to: fileURL)
            print("✅ Staged session to: \(fileURL.path)")
            return fileURL.path
        } catch {
            print("❌ Failed to write JSON file: \(error.localizedDescription)")
            return nil
        }
    }
    
    /// Load all staged session files
    /// - Returns: Array of AppSessionCollection objects
    func loadStagedCollections() -> [AppSessionCollection] {
        guard let files = try? fileManager.contentsOfDirectory(at: stagingDirectory, includingPropertiesForKeys: nil) else {
            return []
        }
        
        let jsonFiles = files.filter { $0.pathExtension == "json" }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        var collections: [AppSessionCollection] = []
        
        for fileURL in jsonFiles {
            guard let data = try? Data(contentsOf: fileURL),
                  let collection = try? decoder.decode(AppSessionCollection.self, from: data) else {
                continue
            }
            collections.append(collection)
        }
        
        return collections
    }
    
    /// Remove a staged file after successful cloud sync
    /// - Parameter filePath: The path to the file to remove
    func removeStagedFile(at filePath: String) {
        let fileURL = URL(fileURLWithPath: filePath)
        try? fileManager.removeItem(at: fileURL)
        print("🗑️ Removed staged file: \(filePath)")
    }
    
    /// Clear all staged files (use with caution)
    func clearAllStagedFiles() {
        guard let files = try? fileManager.contentsOfDirectory(at: stagingDirectory, includingPropertiesForKeys: nil) else {
            return
        }
        
        for fileURL in files {
            try? fileManager.removeItem(at: fileURL)
        }
        print("🗑️ Cleared all staged files")
    }
    
    /// Get count of staged files
    func getStagedFileCount() -> Int {
        guard let files = try? fileManager.contentsOfDirectory(at: stagingDirectory, includingPropertiesForKeys: nil) else {
            return 0
        }
        return files.filter { $0.pathExtension == "json" }.count
    }
}

