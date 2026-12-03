import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var tokenInput: String = ""
    @State private var showToken = false
    @State private var saved = false

    var body: some View {
        Form {
            Section("Gitea Connection") {
                LabeledContent("Cloud Host") {
                    TextField("git.theeranai.dev", text: $appState.cloudHost)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 300)
                }
                LabeledContent("Local Host") {
                    TextField("localhost:3000", text: $appState.localHost)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 300)
                }
            }

            Section("API Token") {
                HStack {
                    if showToken {
                        TextField("Token", text: $tokenInput)
                            .textFieldStyle(.roundedBorder)
                    } else {
                        SecureField("Token", text: $tokenInput)
                            .textFieldStyle(.roundedBorder)
                    }
                    Button {
                        showToken.toggle()
                    } label: {
                        Image(systemName: showToken ? "eye.slash" : "eye")
                    }
                    .buttonStyle(.plain)
                }
                Text("Token เก็บใน Keychain ของ macOS")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Section {
                HStack {
                    Button("บันทึก") {
                        appState.token = tokenInput
                        KeychainService.saveToken(tokenInput)
                        saved = true
                        Task { await appState.fetchRepos() }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(tokenInput.isEmpty)

                    if saved {
                        Label("บันทึกแล้ว", systemImage: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .transition(.opacity)
                    }
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Settings")
        .onAppear {
            tokenInput = appState.token
        }
    }
}
