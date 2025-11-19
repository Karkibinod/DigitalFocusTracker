import SwiftUI

/// Summary card component matching desktop version
struct HeaderCard: View {
    let title: String
    let value: String
    let subtitle: String?
    let icon: String
    let color: CardColor
    
    enum CardColor {
        case blue, green, red, purple, orange
        
        var backgroundColor: Color {
            switch self {
            case .blue: return .blue
            case .green: return .green
            case .red: return .red
            case .purple: return .purple
            case .orange: return .orange
            }
        }
    }
    
    init(title: String, value: String, subtitle: String? = nil, icon: String, color: CardColor = .blue) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.icon = icon
        self.color = color
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.backgroundColor)
                    .frame(width: 48, height: 48)
                
                Text(icon)
                    .font(.system(size: 24))
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

