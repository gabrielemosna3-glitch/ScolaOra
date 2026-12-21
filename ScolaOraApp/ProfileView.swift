import SwiftUI

struct ProfileView: View {
    @ObservedObject var accountManager: LocalAccountManager
    @State private var isEditingName = false
    @State private var tempName = ""
    
    var body: some View {
        NavigationStack {
            List {
                // Sezione Utente
                Section {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.red.opacity(0.2))
                                .frame(width: 56, height: 56)
                            Text(String(accountManager.profile.username.prefix(1)).uppercased())
                                .font(.title2.bold())
                                .foregroundColor(.red)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(accountManager.profile.username)
                                .font(.headline)
                            Text("Account locale • Pronto per Supabase")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button("Modifica") {
                            tempName = accountManager.profile.username
                            isEditingName = true
                        }
                        .font(.subheadline)
                    }
                    .padding(.vertical, 6)
                }
                
                // Preferenze
                Section("Preferenze cottura") {
                    Stepper(value: $accountManager.profile.preferredMinutes, in: 1...30) {
                        HStack {
                            Text("Tempo preferito")
                            Spacer()
                            Text("\(accountManager.profile.preferredMinutes) min")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                // Cronologia
                Section("Ultime paste") {
                    if accountManager.profile.history.isEmpty {
                        Text("Nessuna cottura salvata ancora.")
                            .foregroundColor(.secondary)
                            .font(.subheadline)
                    } else {
                        ForEach(accountManager.profile.history) { record in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(record.name)
                                        .font(.body.weight(.medium))
                                    Text(record.date.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text(formatDuration(record.durationSeconds))
                                    .font(.subheadline.monospacedDigit())
                                    .foregroundColor(.red)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Profilo")
            .alert("Cambia nome", isPresented: $isEditingName) {
                TextField("Il tuo nome", text: $tempName)
                Button("Salva") {
                    let trimmed = tempName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty {
                        accountManager.profile.username = trimmed
                    }
                }
                Button("Annulla", role: .cancel) {}
            }
        }
    }
    
    private func formatDuration(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%d:%02d", mins, secs)
    }
}