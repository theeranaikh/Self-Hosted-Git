import SwiftUI

struct RepoListView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedRepo: Repository?
    @State private var commits: [Commit] = []
    @State private var issues: [Issue] = []

    var body: some View {
        HSplitView {
            List(appState.repos, selection: $selectedRepo) { repo in
                RepoRowView(repo: repo)
                    .tag(repo)
            }
            .frame(minWidth: 300)
            .listStyle(.inset)

            if let repo = selectedRepo {
                RepoDetailView(repo: repo, commits: $commits, issues: $issues)
                    .frame(maxWidth: .infinity)
            } else {
                Text("เลือก repo จากด้านซ้าย")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle("Repositories")
        .task(id: selectedRepo?.id) {
            guard let repo = selectedRepo else { return }
            let owner = repo.fullName.components(separatedBy: "/").first ?? ""
            async let c = GiteaAPI.commits(base: appState.apiBase, token: appState.token, owner: owner, repo: repo.name)
            async let i = GiteaAPI.issues(base: appState.apiBase, token: appState.token, owner: owner, repo: repo.name)
            commits = (try? await c) ?? []
            issues = (try? await i) ?? []
        }
    }
}

struct RepoRowView: View {
    let repo: Repository

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Image(systemName: repo.isPrivate == true ? "lock.fill" : "book")
                    .foregroundColor(repo.isPrivate == true ? .orange : .accentColor)
                Text(repo.name)
                    .font(.headline)
            }
            if let desc = repo.description, !desc.isEmpty {
                Text(desc)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 2)
    }
}

struct RepoDetailView: View {
    let repo: Repository
    @Binding var commits: [Commit]
    @Binding var issues: [Issue]
    @State private var selectedSection = 0

    var body: some View {
        VStack(spacing: 0) {
            repoHeader
            Picker("Section", selection: $selectedSection) {
                Text("Commits").tag(0)
                Text("Issues & PRs").tag(1)
            }
            .pickerStyle(.segmented)
            .padding()

            switch selectedSection {
            case 0:
                CommitListView(commits: commits)
            default:
                IssueListView(issues: issues)
            }
        }
    }

    private var repoHeader: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(repo.fullName)
                    .font(.title2.bold())
                if let desc = repo.description {
                    Text(desc).foregroundColor(.secondary)
                }
            }
            Spacer()
            Link("เปิดใน Gitea", destination: URL(string: repo.htmlUrl)!)
                .buttonStyle(.bordered)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
    }
}

struct CommitListView: View {
    let commits: [Commit]

    var body: some View {
        List(commits) { commit in
            VStack(alignment: .leading, spacing: 2) {
                Text(commit.commit.message.components(separatedBy: "\n").first ?? "")
                    .font(.system(.body, design: .monospaced))
                HStack {
                    Text(commit.commit.author.name)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(String(commit.sha.prefix(7)))
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.blue)
                }
                .font(.caption)
            }
            .padding(.vertical, 2)
        }
        .listStyle(.inset)
    }
}

struct IssueListView: View {
    let issues: [Issue]

    var body: some View {
        List(issues) { issue in
            HStack {
                Image(systemName: issue.isPullRequest ? "arrow.triangle.branch" : "exclamationmark.circle")
                    .foregroundColor(issue.state == "open" ? .green : .purple)
                VStack(alignment: .leading) {
                    Text(issue.title)
                        .font(.headline)
                    Text("#\(issue.number) เปิดโดย \(issue.user?.login ?? "?") · \(issue.state)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 2)
        }
        .listStyle(.inset)
    }
}
