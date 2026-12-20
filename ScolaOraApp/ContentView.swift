import SwiftUI
import ActivityKit

// Palette da ScolaOra
extension Color {
    static let tomatoPrimary = Color(red: 217/255, green: 56/255, blue: 41/255)
    static let tomatoContainer = Color(red: 255/255, green: 237/255, blue: 234/255)
    static let warmSurface = Color(red: 250/255, green: 248/255, blue: 245/255)
    static let surfaceContainer = Color(red: 242/255, green: 240/255, blue: 237/255)
    static let ink = Color(red: 27/255, green: 28/255, blue: 26/255)
    static let inkVariant = Color(red: 71/255, green: 71/255, blue: 69/255)
    static let outlineVariant = Color(red: 228/255, green: 226/255, blue: 223/255)
}

struct PastaItem: Identifiable, Codable, Hashable {
    let id: String
    let brand: String
    let shape: String
    let alDenteMinutes: Int
    let normalMinutes: Int
}

enum CookingLevel: String, CaseIterable, Identifiable {
    case risottata = "Risottata -2m"
    case alDente = "Al Dente"
    case normale = "Normale"

    var id: String { rawValue }

    func seconds(for pasta: PastaItem) -> TimeInterval {
        switch self {
        case .risottata: return TimeInterval(max(1, pasta.alDenteMinutes - 2) * 60)
        case .alDente:   return TimeInterval(pasta.alDenteMinutes * 60)
        case .normale:   return TimeInterval(pasta.normalMinutes * 60)
        }
    }
}

struct HomeSearchView: View {
    @State private var searchText = ""
    @State private var selectedBrand = "All"
    @State private var pastas: [PastaItem] = []

    let brands = ["All", "Barilla", "De Cecco", "Rummo", "La Molisana", "Garofalo"]

    var filteredPastas: [PastaItem] {
        pastas.filter { item in
            let matchesBrand = (selectedBrand == "All") || (item.brand == selectedBrand)
            let q = searchText.trimmingCharacters(in: .whitespaces).lowercased()
            let matchesQuery = q.isEmpty ||
                item.brand.lowercased().contains(q) ||
                item.shape.lowercased().contains(q)
            return matchesBrand && matchesQuery
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.warmSurface.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 16) {
                    // Header
                    Text("ScolaOra")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.ink)
                        .padding(.horizontal, 20)
                        .padding(.top, 8)

                    // Search Bar
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.inkVariant)
                        TextField("Cerca marca o formato...", text: $searchText)
                            .foregroundColor(.ink)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.surfaceContainer)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.outlineVariant, lineWidth: 1)
                    )
                    .cornerRadius(16)
                    .padding(.horizontal, 20)

                    // Brand Pills
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(brands, id: \.self) { brand in
                                let isSelected = (brand == selectedBrand)
                                Button {
                                    selectedBrand = brand
                                } label: {
                                    Text(brand)
                                        .font(.system(size: 13, weight: .medium))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(isSelected ? Color.tomatoPrimary : Color.white)
                                        .foregroundColor(isSelected ? .white : .ink)
                                        .overlay(
                                            Capsule()
                                                .stroke(isSelected ? Color.clear : Color.outlineVariant, lineWidth: 1)
                                        )
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    // Pasta List
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredPastas) { pasta in
                                NavigationLink(value: pasta) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(pasta.brand)
                                                .font(.system(size: 13, weight: .medium))
                                                .foregroundColor(.inkVariant)
                                            Text(pasta.shape)
                                                .font(.system(size: 17, weight: .semibold))
                                                .foregroundColor(.ink)
                                            Text("\(pasta.alDenteMinutes) min Al Dente")
                                                .font(.system(size: 15))
                                                .foregroundColor(.inkVariant)
                                                .monospacedDigit()
                                        }
                                        Spacer()
                                        ZStack {
                                            Circle()
                                                .fill(Color.tomatoContainer)
                                                .frame(width: 40, height: 40)
                                            Image(systemName: "play.fill")
                                                .foregroundColor(.tomatoPrimary)
                                                .font(.system(size: 16))
                                        }
                                    }
                                    .padding(20)
                                    .background(Color.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color.outlineVariant, lineWidth: 1)
                                    )
                                    .cornerRadius(20)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationDestination(for: PastaItem.self) { pasta in
                ActiveTimerView(pasta: pasta)
            }
            .onAppear(perform: loadPastas)
        }
    }

    private func loadPastas() {
        guard let url = Bundle.main.url(forResource: "pasta", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([PastaItem].self, from: data) else {
            return
        }
        pastas = decoded
    }
}

struct ActiveTimerView: View {
    let pasta: PastaItem
    @Environment(\.dismiss) private var dismiss

    @State private var selectedLevel: CookingLevel = .alDente
    @State private var totalSeconds: TimeInterval = 600
    @State private var remainingSeconds: TimeInterval = 600
    @State private var isPaused = false
    @State private var currentActivity: Activity<PastaActivityAttributes>?

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return max(0, min(1, remainingSeconds / totalSeconds))
    }

    var body: some View {
        ZStack {
            Color.warmSurface.ignoresSafeArea()

            VStack(spacing: 28) {
                VStack(spacing: 8) {
                    Text(currentActivity != nil ? "Live Activity Active" : "Timer Pronto")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.tomatoPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.tomatoContainer)
                        .clipShape(Capsule())

                    Text("\(pasta.brand) · \(pasta.shape)")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.ink)
                        .multilineTextAlignment(.center)
                }

                // Circular Countdown Ring
                ZStack {
                    Circle()
                        .stroke(Color.outlineVariant, lineWidth: 10)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color.tomatoPrimary, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.easeOut(duration: 0.25), value: progress)

                    VStack(spacing: 4) {
                        Text(formatTime(remainingSeconds))
                            .font(.system(size: 44, weight: .bold).monospacedDigit())
                            .foregroundColor(.ink)
                        Text("\(selectedLevel.rawValue) · \(isPaused ? "in pausa" : "rimanenti")")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.inkVariant)
                    }
                }
                .frame(width: 240, height: 240)

                // Segmented Cooking Level Toggle
                HStack(spacing: 4) {
                    ForEach(CookingLevel.allCases) { level in
                        let selected = (level == selectedLevel)
                        Button {
                            selectedLevel = level
                            let secs = level.seconds(for: pasta)
                            totalSeconds = secs
                            remainingSeconds = secs
                            isPaused = false
                            updateLiveActivity()
                        } label: {
                            Text(level.rawValue)
                                .font(.system(size: 12, weight: .medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(selected ? Color.white : Color.clear)
                                .foregroundColor(selected ? .tomatoPrimary : .inkVariant)
                                .cornerRadius(10)
                        }
                    }
                }
                .padding(4)
                .background(Color.surfaceContainer)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.outlineVariant, lineWidth: 1)
                )
                .cornerRadius(14)
                .padding(.horizontal, 20)

                Spacer()

                // Action Buttons
                HStack(spacing: 12) {
                    Button {
                        stopLiveActivity()
                        dismiss()
                    } label: {
                        Text("Annulla")
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.surfaceContainer)
                            .foregroundColor(.ink)
                            .overlay(Capsule().stroke(Color.outlineVariant, lineWidth: 1))
                            .clipShape(Capsule())
                    }

                    Button {
                        isPaused.toggle()
                        updateLiveActivity()
                    } label: {
                        Label(isPaused ? "Riprendi" : "Pausa", systemImage: isPaused ? "play.fill" : "pause.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.tomatoPrimary)
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            .padding(.top, 24)
        }
        .navigationTitle("ScolaOra")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            let secs = selectedLevel.seconds(for: pasta)
            totalSeconds = secs
            remainingSeconds = secs
            startLiveActivity()
        }
        .onReceive(ticker) { _ in
            if !isPaused && remainingSeconds > 0 {
                remainingSeconds -= 1
            }
        }
    }

    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = PastaActivityAttributes(brand: pasta.brand, shape: pasta.shape)
        let state = PastaActivityAttributes.ContentState(
            endTime: Date().addingTimeInterval(remainingSeconds),
            totalSeconds: totalSeconds,
            levelLabel: selectedLevel.rawValue,
            isPaused: isPaused,
            pausedRemaining: remainingSeconds
        )
        currentActivity = try? Activity.request(
            attributes: attributes,
            content: .init(state: state, staleDate: nil)
        )
    }

    private func updateLiveActivity() {
        guard let activity = currentActivity else { return }
        let state = PastaActivityAttributes.ContentState(
            endTime: Date().addingTimeInterval(remainingSeconds),
            totalSeconds: totalSeconds,
            levelLabel: selectedLevel.rawValue,
            isPaused: isPaused,
            pausedRemaining: remainingSeconds
        )
        Task {
            await activity.update(.init(state: state, staleDate: nil))
        }
    }

    private func stopLiveActivity() {
        guard let activity = currentActivity else { return }
        Task {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        currentActivity = nil
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(seconds))
        return String(format: "%02d:%02d", s / 60, s % 60)
    }
}