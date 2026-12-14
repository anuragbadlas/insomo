import SwiftUI

struct ResearchView: View {
    @State private var expandedId: UUID? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 10) {
                    Image(systemName: "book.fill")
                        .font(.system(size: 44, weight: .light))
                        .foregroundStyle(InsomoTheme.accentGradient)

                    Text("Research")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)

                    Text("Evidence-based insights on sleep")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundStyle(InsomoTheme.textSecondary)
                }
                .padding(.top, 12)

                ForEach(researchArticles) { article in
                    articleCard(article)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(InsomoTheme.background.ignoresSafeArea())
        .navigationTitle("Research")
        .navigationBarTitleDisplayMode(.large)
    }

    private func articleCard(_ article: ResearchArticle) -> some View {
        let isExpanded = expandedId == article.id

        return Button {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                expandedId = isExpanded ? nil : article.id
            }
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                Text(article.title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(InsomoTheme.textPrimary)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 6) {
                    Text(article.source)
                        .font(.system(size: 11, design: .rounded))
                        .foregroundStyle(InsomoTheme.accentSoft)
                    Text("•")
                        .foregroundStyle(InsomoTheme.textMuted)
                    Text(article.year)
                        .font(.system(size: 11, design: .rounded))
                        .foregroundStyle(InsomoTheme.textMuted)

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(InsomoTheme.textMuted)
                }

                Text(article.summary)
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(InsomoTheme.textSecondary)
                    .lineLimit(isExpanded ? nil : 3)

                if isExpanded {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Key Findings")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(InsomoTheme.accentSoft)
                            .padding(.top, 4)

                        ForEach(article.keyFindings, id: \.self) { finding in
                            HStack(alignment: .top, spacing: 8) {
                                Circle()
                                    .fill(InsomoTheme.accentSoft)
                                    .frame(width: 5, height: 5)
                                    .padding(.top, 6)
                                Text(finding)
                                    .font(.system(size: 13, design: .rounded))
                                    .foregroundStyle(InsomoTheme.textSecondary)
                            }
                        }
                    }
                    .transition(.opacity)
                }
            }
            .softCard()
        }
        .buttonStyle(.plain)
    }
}
