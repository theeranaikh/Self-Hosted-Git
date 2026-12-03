import SwiftUI

struct RemoteSwitcherView: View {
    @EnvironmentObject var appState: AppState
    @State private var repoPath: String = ""
    @State private var currentRemote: String = ""
    @State private var statusMessage: String = ""
    @State private var statusIsError = false

    var body: some View {
        Form {
            Section("Local Repository Path") {
                HStack {
                    TextField("เช่น /Users/you/workspace/myrepo", text: $repoPath)
                    Button("เลือก") {
                        selectFolder()
                    }
                }
                if !currentRemote.isEmpty {
                    HStack {
                        Text("Current remote:")
                            .foregroundColor(.secondary)
                        Text(currentRemote)
                            .font(.system(.body, design: .monospaced))
                            .foregroundColor(currentRemote.contains(appState.cloudHost) ? .blue : .orange)
                    }
                }
            }

            Section("Switch Remote") {
                HStack(spacing: 16) {
                    Button {
                        switchTo(.local)
                    } label: {
                        Label("Local", systemImage: "desktopcomputer")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(currentRemote.contains(appState.localHost) ? .orange : .secondary)

                    Button {
                        switchTo(.cloud)
                    } label: {
                        Label("Cloud", systemImage: "cloud")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(currentRemote.contains(appState.cloudHost) ? .blue : .secondary)
                }
            }

            if !statusMessage.isEmpty {
                Section {
                    HStack {
                        Image(systemName: statusIsError ? "xmark.circle.fill" : "checkmark.circle.fill")
                            .foregroundColor(statusIsError ? .red : .green)
                        Text(statusMessage)
                    }
                }
            }

            Section("Hosts") {
                LabeledContent("Cloud") {
                    Text(appState.cloudHost)
                        .foregroundColor(.secondary)
                }
                LabeledContent("Local") {
                    Text(appState.localHost)
                        .foregroundColor(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Remote Switcher")
        .onChange(of: repoPath) { _, newPath in
            if !newPath.isEmpty {
                refreshRemote()
            }
        }
    }

    private func selectFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.message = "เลือก git repository"
        if panel.runModal() == .OK, let url = panel.url {
            repoPath = url.path
        }
    }

    private func refreshRemote() {
        currentRemote = GitRemoteService.currentRemote(repoPath: repoPath)
    }

    private func switchTo(_ target: RemoteTarget) {
        guard !repoPath.isEmpty else {
            statusMessage = "กรุณาเลือก repository ก่อน"
            statusIsError = true
            return
        }
        GitRemoteService.switchRemote(
            repoPath: repoPath,
            to: target,
            cloudHost: appState.cloudHost,
            localHost: appState.localHost
        )
        refreshRemote()
        statusMessage = "สลับไปใช้ \(target.rawValue) เรียบร้อย"
        statusIsError = false
    }
}
