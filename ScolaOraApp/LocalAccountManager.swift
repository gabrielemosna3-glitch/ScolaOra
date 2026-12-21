import Foundation
import SwiftUI

struct PastaRecord: Identifiable, Codable {
    var id = UUID()
    var name: String
    var durationSeconds: Int
    var date: Date
}

struct UserProfile: Codable {
    var username: String
    var preferredMinutes: Int
    var history: [PastaRecord]
}

@MainActor
class LocalAccountManager: ObservableObject {
    @Published var profile: UserProfile {
        didSet { save() }
    }
    
    private let key = "scolaora_local_profile"
    
    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            self.profile = decoded
        } else {
            self.profile = UserProfile(username: "Chef", preferredMinutes: 9, history: [])
        }
    }
    
    func addRecord(name: String, seconds: Int) {
        let record = PastaRecord(name: name, durationSeconds: seconds, date: Date())
        profile.history.insert(record, at: 0)
        // Teniamo solo gli ultimi 20 timer in locale
        if profile.history.count > 20 {
            profile.history.removeLast()
        }
    }
    
    private func save() {
        if let encoded = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }
}