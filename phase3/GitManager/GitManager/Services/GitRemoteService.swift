import Foundation

enum GitRemoteService {
    @discardableResult
    static func run(_ args: [String], at path: String? = nil) -> String {
        let proc = Process()
        let pipe = Pipe()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/git")
        proc.arguments = args
        if let path { proc.currentDirectoryURL = URL(fileURLWithPath: path) }
        proc.standardOutput = pipe
        proc.standardError = pipe
        try? proc.run()
        proc.waitUntilExit()
        return String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
    }

    static func switchRemote(repoPath: String, to target: RemoteTarget, cloudHost: String, localHost: String) {
        let currentURL = run(["remote", "get-url", "origin"], at: repoPath)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let repoName = currentURL
            .components(separatedBy: "/").suffix(2).joined(separator: "/")
            .replacingOccurrences(of: ".git", with: "")

        let newURL: String
        switch target {
        case .cloud:
            newURL = "https://\(cloudHost)/\(repoName).git"
        case .local:
            newURL = "http://\(localHost)/\(repoName).git"
        }
        run(["remote", "set-url", "origin", newURL], at: repoPath)
    }

    static func currentRemote(repoPath: String) -> String {
        run(["remote", "get-url", "origin"], at: repoPath)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func status(repoPath: String) -> String {
        run(["status", "--short"], at: repoPath)
    }
}
