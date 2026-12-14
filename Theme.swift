import SwiftUI

// MARK: - Insomo Design System (Calming & Minimal)

enum InsomoTheme {
    // MARK: Core Palette — Deep, soothing tones
    static let background = Color(red: 0.04, green: 0.04, blue: 0.09)
    static let surface = Color(red: 0.08, green: 0.08, blue: 0.14)
    static let surfaceElevated = Color(red: 0.11, green: 0.11, blue: 0.18)

    // Soft, muted accents — not harsh
    static let accent = Color(red: 0.56, green: 0.49, blue: 0.98)         // Soft lavender
    static let accentSoft = Color(red: 0.42, green: 0.55, blue: 0.95)     // Calming blue
    static let mint = Color(red: 0.40, green: 0.82, blue: 0.72)           // Soft teal
    static let peach = Color(red: 0.95, green: 0.72, blue: 0.56)          // Warm peach
    static let rose = Color(red: 0.85, green: 0.50, blue: 0.62)           // Muted rose
    static let golden = Color(red: 0.90, green: 0.78, blue: 0.45)         // Warm gold

    // Text — high contrast for readability
    static let textPrimary = Color.white.opacity(0.92)
    static let textSecondary = Color.white.opacity(0.50)
    static let textMuted = Color.white.opacity(0.28)

    // MARK: Gradients — Soft, dreamy blends
    static let heroGradient = LinearGradient(
        colors: [
            Color(red: 0.10, green: 0.08, blue: 0.22),
            Color(red: 0.06, green: 0.05, blue: 0.14),
            background
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let cardGradient = LinearGradient(
        colors: [surface.opacity(0.9), surfaceElevated.opacity(0.5)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let accentGradient = LinearGradient(
        colors: [accent.opacity(0.85), accentSoft],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let mintGradient = LinearGradient(
        colors: [mint.opacity(0.7), Color(red: 0.28, green: 0.65, blue: 0.60)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let warmGradient = LinearGradient(
        colors: [peach.opacity(0.7), rose.opacity(0.5)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: Severity
    static func severityColor(_ severity: InsomniaSeverity) -> Color {
        switch severity {
        case .healthy: return mint
        case .mild: return golden
        case .moderate: return peach
        case .severe: return rose
        }
    }

    static func durationColor(_ hours: Double) -> Color {
        if hours >= 7 { return mint }
        else if hours >= 6 { return golden }
        else { return rose }
    }
}

// MARK: - Soft Card (No harsh borders)

struct SoftCardModifier: ViewModifier {
    var padding: CGFloat = 20
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(InsomoTheme.surface.opacity(0.65))
                    .shadow(color: Color.black.opacity(0.15), radius: 10, y: 4)
            )
    }
}

extension View {
    func softCard(padding: CGFloat = 20) -> some View {
        modifier(SoftCardModifier(padding: padding))
    }
}
