import SwiftUI

struct YogaView: View {
    @State private var expandedId: UUID? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 10) {
                    Image(systemName: "figure.yoga")
                        .font(.system(size: 44, weight: .light))
                        .foregroundStyle(InsomoTheme.warmGradient)

                    Text("Sleep Yoga")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)

                    Text("Gentle poses to calm your mind before sleep")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundStyle(InsomoTheme.textSecondary)
                }
                .padding(.top, 12)

                // Pose cards
                ForEach(yogaPoses) { pose in
                    poseCard(pose)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(InsomoTheme.background.ignoresSafeArea())
        .navigationTitle("Yoga")
        .navigationBarTitleDisplayMode(.large)
    }

    private func poseCard(_ pose: YogaPose) -> some View {
        let isExpanded = expandedId == pose.id

        return Button {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                expandedId = isExpanded ? nil : pose.id
            }
        } label: {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    Image(pose.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(pose.name)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(InsomoTheme.textPrimary)
                        Text(pose.duration)
                            .font(.system(size: 12, design: .rounded))
                            .foregroundStyle(InsomoTheme.textMuted)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(InsomoTheme.textMuted)
                }

                if !isExpanded {
                    Text(pose.description)
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(InsomoTheme.textSecondary)
                        .lineLimit(2)
                }

                if isExpanded {
                    // Full image when expanded
                    Image(pose.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 160)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    Text(pose.description)
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(InsomoTheme.textSecondary)

                    Text("Steps")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(InsomoTheme.peach)

                    ForEach(Array(pose.steps.enumerated()), id: \.offset) { i, step in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(i + 1)")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundStyle(InsomoTheme.peach)
                                .frame(width: 20, height: 20)
                                .background(Circle().fill(InsomoTheme.peach.opacity(0.12)))

                            Text(step)
                                .font(.system(size: 13, design: .rounded))
                                .foregroundStyle(InsomoTheme.textSecondary)
                        }
                    }

                    Text("Benefits")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(InsomoTheme.mint)
                        .padding(.top, 4)

                    ForEach(pose.benefits, id: \.self) { benefit in
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(InsomoTheme.mint)
                                .frame(width: 5, height: 5)
                                .padding(.top, 6)
                            Text(benefit)
                                .font(.system(size: 13, design: .rounded))
                                .foregroundStyle(InsomoTheme.textSecondary)
                        }
                    }
                }
            }
            .softCard()
        }
        .buttonStyle(.plain)
    }
}
