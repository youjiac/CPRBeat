import SwiftUI
import AudioToolbox

@main
struct CPRBeatApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

/// CPR 按壓節拍器：每分鐘 110 下，30 下提示換氣（受過訓練者）或持續按壓
struct ContentView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case handsOnly = "只按壓"
        case thirtyTwo = "30:2"
        var id: Self { self }
    }

    @State private var running = false
    @State private var count = 0
    @State private var cycles = 0
    @State private var beat = false
    @State private var mode = Mode.handsOnly
    @State private var breathing = false
    @State private var sound = true
    @State private var loop: Task<Void, Never>?

    private let bpm = 110.0

    var body: some View {
        VStack(spacing: 28) {
            Picker("模式", selection: $mode) {
                ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .disabled(running)
            .accessibilityIdentifier("modePicker")

            Spacer()

            ZStack {
                Circle()
                    .fill(.red.opacity(0.12))
                    .scaleEffect(beat ? 1.15 : 0.9)
                Image(systemName: breathing ? "lungs.fill" : "heart.fill")
                    .font(.system(size: 120))
                    .foregroundStyle(breathing ? .blue : .red)
                    .scaleEffect(beat ? 1.1 : 0.85)
                    .contentTransition(.symbolEffect(.replace))
            }
            .frame(width: 260, height: 260)
            .animation(.easeOut(duration: 60 / bpm / 2), value: beat)

            VStack(spacing: 6) {
                Text(breathing ? "人工呼吸 2 次" : "\(count)")
                    .font(.system(size: breathing ? 36 : 88, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .accessibilityIdentifier("countLabel")
                Text(running ? "用力壓、快快壓，胸口回彈" : "先打 119，再開始")
                    .foregroundStyle(.secondary)
                if cycles > 0 {
                    Text("第 \(cycles + 1) 輪").font(.footnote).foregroundStyle(.tertiary)
                }
            }

            Spacer()

            HStack(spacing: 16) {
                Button {
                    sound.toggle()
                } label: {
                    Image(systemName: sound ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .frame(width: 56, height: 56)
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("soundButton")

                Button(action: toggle) {
                    Label(running ? "停止" : "開始", systemImage: running ? "stop.fill" : "play.fill")
                        .font(.title2.bold())
                        .frame(maxWidth: .infinity, minHeight: 56)
                }
                .buttonStyle(.borderedProminent)
                .tint(running ? .gray : .red)
                .accessibilityIdentifier("startStopButton")

                Link(destination: URL(string: "tel://119")!) {
                    Image(systemName: "phone.fill").frame(width: 56, height: 56)
                }
                .buttonStyle(.bordered)
                .tint(.red)
            }
        }
        .padding(24)
        .sensoryFeedback(.impact(weight: .heavy), trigger: count)
    }

    private func toggle() {
        if running {
            loop?.cancel()
            running = false
            breathing = false
            return
        }
        count = 0
        cycles = 0
        running = true
        loop = Task { @MainActor in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(60 / bpm))
                guard !Task.isCancelled else { break }
                count += 1
                beat.toggle()
                if sound { AudioServicesPlaySystemSound(1104) }

                if mode == .thirtyTwo && count == 30 {
                    breathing = true
                    try? await Task.sleep(for: .seconds(4))
                    breathing = false
                    count = 0
                    cycles += 1
                } else if mode == .handsOnly && count == 100 {
                    count = 0
                    cycles += 1
                }
            }
        }
    }
}

#Preview { ContentView() }
