import Foundation

struct RepoSearchResult: Codable {
    let data: [Repository]
    let ok: Bool
}

struct Repository: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let fullName: String
    let htmlUrl: String
    let cloneUrl: String?
    let description: String?
    let isPrivate: Bool?
    let updatedAt: String?
    let starsCount: Int?
    let forksCount: Int?

    enum CodingKeys: String, CodingKey {
        case id, name
        case fullName = "full_name"
        case htmlUrl = "html_url"
        case cloneUrl = "clone_url"
        case description
        case isPrivate = "private"
        case updatedAt = "updated_at"
        case starsCount = "stars_count"
        case forksCount = "forks_count"
    }
}

struct Commit: Codable, Identifiable {
    let sha: String
    let commit: CommitDetail

    var id: String { sha }

    struct CommitDetail: Codable {
        let message: String
        let author: Author
        let committer: Author

        struct Author: Codable {
            let name: String
            let email: String
            let date: String
        }
    }
}

struct Issue: Codable, Identifiable {
    let id: Int
    let number: Int
    let title: String
    let state: String
    let user: IssueUser?
    let createdAt: String
    let pullRequest: PullRequestRef?

    var isPullRequest: Bool { pullRequest != nil }

    struct PullRequestRef: Codable {
        let merged: Bool?
    }

    struct IssueUser: Codable {
        let login: String
    }
}

struct WorkflowRun: Codable, Identifiable {
    let id: Int
    let name: String
    let status: String
    let conclusion: String?
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, name, status, conclusion
        case createdAt = "created_at"
    }
}
