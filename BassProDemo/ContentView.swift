import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            HotThisWeekView()
                .tabItem {
                    Label("Hot This Week", systemImage: "flame.fill")
                }

            OutfitterPicksView()
                .tabItem {
                    Label("Outfitters", systemImage: "star.fill")
                }

            AccountView()
                .tabItem {
                    Label("Account", systemImage: "person.fill")
                }
        }
    }
}

#Preview {
    ContentView()
}
