import Foundation

enum RemoteTarget: String, CaseIterable {
    case local = "local"
    case cloud = "cloud"
}

@MainActor
final class AppState: ObservableObject {
    @Published var cloudHost: String = "git.theeranai.dev"
    @Published var localHost: String = "localhost:3000"
    @Published var token: String = KeychainService.loadToken() ?? ""
    @Published var repos: [Repository] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    var apiBase: URL {
        URL(string: "https://\(cloudHost)/api/v1")!
    }

    var localApiBase: URL {
        URL(string: "http://\(localHost)/api/v1")!
    }

    func fetchRepos(target: RemoteTarget = .cloud) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let base = target == .cloud ? apiBase : localApiBase
        guard var components = URLComponents(url: base.appendingPathComponent("repos/search"), resolvingAgainstBaseURL: false) else {
            return
        }
        components.queryItems = [
            URLQueryItem(name: "limit", value: "50"),
            URLQueryItem(name: "token", value: token)
        ]
        guard let url = components.url else { return }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let result = try JSONDecoder().decode(RepoSearchResult.self, from: data)
            repos = result.data
        } catch {
            errorMessage = "โหลด repo ไม่สำเร็จ: \(error.localizedDescription)"
        }
    }
}
