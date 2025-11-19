import SwiftUI
import Combine

/// Live session indicator showing current active app in real-time
struct LiveSessionView: View {
    let session: AppSession
    @State private var currentDuration: TimeInterval = 0
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        HStack {
            Circle()
                .fill(Color.blue)
                .frame(width: 8, height: 8)
                .opacity(0.8)
            
            Text("LIVE")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.blue)
            
            Text(session.appName)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(formatDuration(currentDuration))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.blue.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                )
        )
        .onReceive(timer) { _ in
            // Update duration every second
            currentDuration = Date().timeIntervalSince(session.startTime)
        }
        .onAppear {
            currentDuration = Date().timeIntervalSince(session.startTime)
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

