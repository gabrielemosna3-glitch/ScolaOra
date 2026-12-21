import SwiftUI

struct MainTabView: View {
    @StateObject private var accountManager = LocalAccountManager()
    
    var body: some View {
        TabView {
            ContentView() // La tua vista Timer esistente
                .tabItem {
                    Label("Timer", systemImage: "timer")
                }
            
            ProfileView(accountManager: accountManager)
                .tabItem {
                    Label("Profilo", systemImage: "person.circle")
                }
        }
        .tint(.red)
    }
}