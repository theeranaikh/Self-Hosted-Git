import Foundation

enum GiteaAPI {
    static func repos(base: URL, token: String) async throws -> [Repository] {
        var components = URLComponents(url: base.appendingPathComponent("repos/search"), resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "limit", value: "50"),
            URLQueryItem(name: "token", value: token)
        ]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        let result = try JSONDecoder().decode(RepoSearchResult.self, from: data)
        return result.data
    }

    static func commits(base: URL, token: String, owner: String, repo: String, limit: Int = 30) async throws -> [Commit] {
        var components = URLComponents(url: base.appendingPathComponent("repos/\(owner)/\(repo)/commits"), resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "token", value: token)
        ]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        return try JSONDecoder().decode([Commit].self, from: data)
    }

    static func issues(base: URL, token: String, owner: String, repo: String, limit: Int = 30) async throws -> [Issue] {
        var components = URLComponents(url: base.appendingPathComponent("repos/\(owner)/\(repo)/issues"), resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "token", value: token)
        ]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        return try JSONDecoder().decode([Issue].self, from: data)
    }

    static func workflowRuns(base: URL, token: String, owner: String, repo: String) async throws -> [WorkflowRun] {
        var components = URLComponents(url: base.appendingPathComponent("repos/\(owner)/\(repo)/actions/tasks"), resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "token", value: token)
        ]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let entries = (json?["workflow_runs"] as? [[String: Any]]) ?? []
        let reencoded = try JSONSerialization.data(withJSONObject: entries)
        return try JSONDecoder().decode([WorkflowRun].self, from: reencoded)
    }
}
