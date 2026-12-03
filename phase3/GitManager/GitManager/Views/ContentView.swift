import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab: SidebarItem = .repos

    var body: some View {
        NavigationSplitView {
            SidebarView(selectedTab: $selectedTab)
        } detail: {
            switch selectedTab {
            case .repos:
                RepoListView()
            case .remote:
                RemoteSwitcherView()
            case .settings:
                SettingsView()
            }
        }
        .frame(minWidth: 800, minHeight: 500)
        .task {
            if !appState.token.isEmpty {
                await appState.fetchRepos()
            }
        }
    }
}

enum SidebarItem: String, CaseIterable, Identifiable {
    case repos = "Repositories"
    case remote = "Remote Switcher"
    case settings = "Settings"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .repos: "folder"
        case .remote: "arrow.triangle.2.circlepath"
        case .settings: "gearshape"
        }
    }
}

struct SidebarView: View {
    @Binding var selectedTab: SidebarItem

    var body: some View {
        List(selection: $selectedTab) {
            ForEach(SidebarItem.allCases) { item in
                Label(item.rawValue, systemImage: item.icon)
                    .tag(item)
            }
        }
        .navigationTitle("Git Manager")
        .listStyle(.sidebar)
    }
}
