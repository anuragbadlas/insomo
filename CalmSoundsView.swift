import SwiftUI
import AVFoundation

// MARK: - Sound Data

struct SleepSound: Identifiable {
    let id = UUID()
    let name: String
    let subtitle: String
    let icon: String
    let color: Color
    let fileName: String // without extension
    let duration: String
}

let sleepSounds: [SleepSound] = [
    SleepSound(
        name: "Om Chant",
        subtitle: "Ancient healing vibration",
        icon: "waveform.circle.fill",
        color: Color(red: 0.56, green: 0.49, blue: 0.98),
        fileName: "om_chant",
        duration: "Looped"
    ),
    SleepSound(
        name: "Om Shanti",
        subtitle: "Peaceful mantra for stillness",
        icon: "circle.hexagongrid.fill",
        color: Color(red: 0.85, green: 0.50, blue: 0.62),
        fileName: "om_shanti",
        duration: "Looped"
    ),
    SleepSound(
        name: "Night Theme",
        subtitle: "Gentle nocturnal ambience",
        icon: "moon.stars.fill",
        color: Color(red: 0.42, green: 0.55, blue: 0.95),
        fileName: "night_theme",
        duration: "Looped"
    ),
    SleepSound(
        name: "Cosmic Waves",
        subtitle: "Deep space frequencies",
        icon: "sparkles",
        color: Color(red: 0.40, green: 0.82, blue: 0.72),
        fileName: "cosmic_waves",
        duration: "Looped"
    )
]

// MARK: - Audio Player Manager

class SoundPlayer: ObservableObject {
    @Published var isPlaying = false
    @Published var currentSoundId: UUID? = nil
    @Published var progress: Double = 0

    private var player: AVAudioPlayer?
    private var timer: Timer?

    func play(_ sound: SleepSound) {
        // If same sound is playing, stop it
        if currentSoundId == sound.id && isPlaying {
            stop()
            return
        }

        stop()

        guard let url = Bundle.main.url(forResource: sound.fileName, withExtension: "mp3") else {
            // File not found — show as selected but can't play
            currentSoundId = sound.id
            return
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)

            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = -1 // loop forever
            player?.play()
            isPlaying = true
            currentSoundId = sound.id

            timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
                guard let self = self, let player = self.player else { return }
                if player.duration > 0 {
                    self.progress = player.currentTime / player.duration
                }
            }
        } catch {
            currentSoundId = nil
        }
    }

    func stop() {
        player?.stop()
        player = nil
        timer?.invalidate()
        timer = nil
        isPlaying = false
        currentSoundId = nil
        progress = 0
    }
}

// MARK: - Calm Sounds View

struct CalmSoundsView: View {
    @StateObject private var player = SoundPlayer()
    @State private var selectedTimer: Int = 0 // 0 = no timer

    let timerOptions = [0, 10, 20, 30, 60]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                // Header
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(InsomoTheme.accent.opacity(0.08))
                            .frame(width: 100, height: 100)
                            .blur(radius: 20)

                        Image(systemName: "waveform.path")
                            .font(.system(size: 44, weight: .light))
                            .foregroundStyle(InsomoTheme.accentGradient)
                            .symbolEffect(.pulse, isActive: player.isPlaying)
                    }

                    Text("Calm Sounds")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)

                    Text("Soothing frequencies for deep sleep")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundStyle(InsomoTheme.textSecondary)
                }
                .padding(.top, 12)

                // Now Playing
                if let currentId = player.currentSoundId,
                   let sound = sleepSounds.first(where: { $0.id == currentId }) {
                    nowPlayingCard(sound)
                        .padding(.horizontal, 24)
                }

                // Sound Cards
                VStack(spacing: 14) {
                    ForEach(sleepSounds) { sound in
                        soundCard(sound)
                    }
                }
                .padding(.horizontal, 24)

                // Sleep Timer
                VStack(alignment: .leading, spacing: 14) {
                    Text("Sleep Timer")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)

                    HStack(spacing: 10) {
                        ForEach(timerOptions, id: \.self) { mins in
                            Button {
                                withAnimation(.spring(response: 0.3)) {
                                    selectedTimer = mins
                                }
                            } label: {
                                Text(mins == 0 ? "Off" : "\(mins)m")
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                                    .foregroundStyle(selectedTimer == mins ? .white : InsomoTheme.textSecondary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(
                                        Capsule()
                                            .fill(selectedTimer == mins ? InsomoTheme.accent : InsomoTheme.surface)
                                    )
                            }
                        }
                    }
                }
                .softCard()
                .padding(.horizontal, 24)

                // Frequency Info
                VStack(alignment: .leading, spacing: 14) {
                    Text("Binaural Frequencies")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)

                    HStack(spacing: 20) {
                        VStack(spacing: 6) {
                            Image(systemName: "ear.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(InsomoTheme.accentSoft)
                            Text("Left Ear")
                                .font(.system(size: 11, design: .rounded))
                                .foregroundStyle(InsomoTheme.textMuted)
                            Text("136.1 Hz")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(InsomoTheme.accent)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(InsomoTheme.accent.opacity(0.06))
                        )

                        VStack(spacing: 6) {
                            Image(systemName: "ear.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(InsomoTheme.mint)
                                .scaleEffect(x: -1)
                            Text("Right Ear")
                                .font(.system(size: 11, design: .rounded))
                                .foregroundStyle(InsomoTheme.textMuted)
                            Text("140.1 Hz")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(InsomoTheme.mint)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(InsomoTheme.mint.opacity(0.06))
                        )
                    }
                }
                .softCard()
                .padding(.horizontal, 24)

                // Headphone Disclaimer
                HStack(spacing: 12) {
                    Image(systemName: "headphones")
                        .font(.system(size: 20))
                        .foregroundStyle(InsomoTheme.golden)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("⚠️ Headphone Advisory")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(InsomoTheme.golden)
                        Text("Use headphones for binaural effect. Keep volume under 50% for safe listening.")
                            .font(.system(size: 12, design: .rounded))
                            .foregroundStyle(InsomoTheme.textSecondary)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(InsomoTheme.golden.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(InsomoTheme.golden.opacity(0.15), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 40)
        }
        .background(InsomoTheme.background.ignoresSafeArea())
        .navigationTitle("Calm Sounds")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Now Playing Card

    private func nowPlayingCard(_ sound: SleepSound) -> some View {
        VStack(spacing: 16) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(sound.color.opacity(0.15))
                        .frame(width: 50, height: 50)

                    Image(systemName: "waveform")
                        .font(.system(size: 18))
                        .foregroundStyle(sound.color)
                        .symbolEffect(.variableColor.iterative, isActive: player.isPlaying)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("Now Playing")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(InsomoTheme.textMuted)
                        .textCase(.uppercase)
                        .tracking(0.5)
                    Text(sound.name)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)
                }

                Spacer()

                Button {
                    player.stop()
                } label: {
                    Image(systemName: "stop.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(InsomoTheme.rose.opacity(0.8)))
                }
            }

            // Animated waveform bar
            HStack(spacing: 3) {
                ForEach(0..<20, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(sound.color.opacity(player.isPlaying ? 0.8 : 0.2))
                        .frame(width: 4, height: player.isPlaying ? CGFloat.random(in: 6...24) : 6)
                        .animation(
                            .easeInOut(duration: 0.5)
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 0.05),
                            value: player.isPlaying
                        )
                }
            }
            .frame(height: 24)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(sound.color.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(sound.color.opacity(0.15), lineWidth: 1)
                )
        )
    }

    // MARK: - Sound Card

    private func soundCard(_ sound: SleepSound) -> some View {
        let isActive = player.currentSoundId == sound.id

        return Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                player.play(sound)
            }
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(sound.color.opacity(isActive ? 0.25 : 0.10))
                        .frame(width: 52, height: 52)

                    Image(systemName: sound.icon)
                        .font(.system(size: 22, weight: .light))
                        .foregroundStyle(sound.color)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(sound.name)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(InsomoTheme.textPrimary)
                    Text(sound.subtitle)
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(InsomoTheme.textMuted)
                }

                Spacer()

                ZStack {
                    Circle()
                        .fill(isActive ? sound.color : InsomoTheme.surfaceElevated)
                        .frame(width: 40, height: 40)

                    Image(systemName: isActive && player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(isActive ? .white : sound.color)
                }
            }
            .softCard()
        }
        .buttonStyle(.plain)
    }
}
