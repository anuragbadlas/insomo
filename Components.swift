import SwiftUI

// MARK: - Star Rating View

struct StarRatingView: View {
    @Binding var rating: Int
    var maxRating: Int = 5
    var label: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !label.isEmpty {
                Text(label)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(InsomoTheme.textSecondary)
            }
            HStack(spacing: 10) {
                ForEach(1...maxRating, id: \.self) { index in
                    Image(systemName: index <= rating ? "star.fill" : "star")
                        .font(.system(size: 26))
                        .foregroundStyle(index <= rating ? InsomoTheme.golden : InsomoTheme.textMuted)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                rating = index
                            }
                        }
                }
            }
        }
    }
}

// MARK: - Score Badge

struct ScoreBadge: View {
    let severity: InsomniaSeverity

    var body: some View {
        Text(severity.rawValue)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(InsomoTheme.severityColor(severity).opacity(0.15))
            )
            .foregroundStyle(InsomoTheme.severityColor(severity))
    }
}

// MARK: - Circular Progress

struct CircularProgress: View {
    let progress: Double
    let label: String
    var color: Color = InsomoTheme.accent
    var size: CGFloat = 100

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.10), lineWidth: 8)

            Circle()
                .trim(from: 0, to: min(progress, 1.0))
                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 1.0), value: progress)

            VStack(spacing: 2) {
                Text("\(Int(progress * 100))")
                    .font(.system(size: size * 0.28, weight: .bold, design: .rounded))
                    .foregroundStyle(InsomoTheme.textPrimary)
                Text(label)
                    .font(.system(size: size * 0.11))
                    .foregroundStyle(InsomoTheme.textSecondary)
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Section Title (Clean)

struct SectionTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.title3.weight(.semibold))
            .foregroundStyle(InsomoTheme.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Time Helpers

func formatTime(_ date: Date) -> String {
    let f = DateFormatter()
    f.dateFormat = "h:mm a"
    return f.string(from: date)
}

func formatDuration(_ hours: Double) -> String {
    let h = Int(hours)
    let m = Int((hours - Double(h)) * 60)
    if m == 0 { return "\(h)h" }
    return "\(h)h \(m)m"
}

// MARK: - Empty State

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 52, weight: .light))
                .foregroundStyle(InsomoTheme.textMuted)

            Text(title)
                .font(.headline)
                .foregroundStyle(InsomoTheme.textSecondary)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(InsomoTheme.textMuted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 260)
        }
        .padding(50)
        .frame(maxWidth: .infinity)
    }
}
