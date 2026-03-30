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

            DealsView()
                .tabItem {
                    Label("Deals", systemImage: "tag.fill")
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
