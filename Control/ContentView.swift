import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ChatView()
                .tabItem { Label("Chat", systemImage: "message") }
            BrowserView()
                .tabItem { Label("Browser", systemImage: "globe") }
            ModulesView()
                .tabItem { Label("Modules", systemImage: "puzzlepiece.extension") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Your identity") {
                    Text("You are your profile key")
                    Text(Identity.shared.fingerprint)
                        .font(.footnote.monospaced())
                        .textSelection(.enabled)
                }
                Section("About") {
                    Text("Control for iPhone is a companion app. iOS does not allow launcher replacement, so this app carries Control's chat, walkie, and browser — not the Android home screen.")
                }
            }
            .navigationTitle("Settings")
        }
    }
}
