import SwiftUI

struct HerbsView: View {
    @State private var expandedId: UUID? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 10) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 44, weight: .light))
                        .foregroundStyle(InsomoTheme.mintGradient)

                    Text("Herbal Remedies")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)

                    Text("Natural herbs that support restful sleep")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundStyle(InsomoTheme.textSecondary)
                }
                .padding(.top, 12)

                // Disclaimer
                HStack(spacing: 10) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 14))
                        .foregroundStyle(InsomoTheme.accentSoft)
                    Text("For educational purposes. Consult a healthcare provider before use.")
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(InsomoTheme.textMuted)
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(InsomoTheme.accentSoft.opacity(0.06))
                )

                // Cards
                ForEach(herbsData) { herb in
                    herbCard(herb)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(InsomoTheme.background.ignoresSafeArea())
        .navigationTitle("Herbs")
        .navigationBarTitleDisplayMode(.large)
    }

    private func herbCard(_ herb: Herb) -> some View {
        let isExpanded = expandedId == herb.id

        return Button {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                expandedId = isExpanded ? nil : herb.id
            }
        } label: {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    Image(herb.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(herb.name)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(InsomoTheme.textPrimary)
                        Text(herb.scientificName)
                            .font(.system(size: 12, design: .rounded))
                            .foregroundStyle(InsomoTheme.mint.opacity(0.7))
                            .italic()
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(InsomoTheme.textMuted)
                }

                Text(herb.description)
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(InsomoTheme.textSecondary)
                    .lineLimit(isExpanded ? nil : 2)

                if isExpanded {
                    // Full image when expanded
                    Image(herb.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 160)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    VStack(alignment: .leading, spacing: 12) {
                        infoBlock(icon: "cup.and.saucer.fill", title: "How to use", text: herb.usage, color: InsomoTheme.mint)
                        infoBlock(icon: "exclamationmark.circle", title: "Precautions", text: herb.precautions, color: InsomoTheme.golden)
                    }
                    .padding(.top, 4)
                    .transition(.opacity)
                }
            }
            .softCard()
        }
        .buttonStyle(.plain)
    }

    private func infoBlock(icon: String, title: String, text: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundStyle(color)
                Text(title)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(color)
            }
            Text(text)
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(InsomoTheme.textSecondary)
        }
    }
}
