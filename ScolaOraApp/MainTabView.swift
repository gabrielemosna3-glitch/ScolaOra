import SwiftUI

struct MainTabView: View {
    @StateObject private var accountManager = LocalAccountManager()
    
    var body: some View {
        TabView {
            HomeSearchView()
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
