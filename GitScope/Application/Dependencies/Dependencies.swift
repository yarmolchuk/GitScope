//
//  Dependencies.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 07.09.2025.
//

import Dependencies

extension DependencyValues {
    var gitHubRepository: GitHubRepositoryProtocol {
        get { self[GitHubRepositoryKey.self] }
        set { self[GitHubRepositoryKey.self] = newValue }
    }
}

private enum GitHubRepositoryKey: DependencyKey {
    static let liveValue: GitHubRepositoryProtocol = GitHubRepository(
        httpClient: HTTPClient.production(errorResolver: DefaultErrorResolver())
    )
}
