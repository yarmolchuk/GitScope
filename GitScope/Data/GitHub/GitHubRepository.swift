//
//  GitHubRepository.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 03.09.2025.
//

import Foundation

protocol GitHubRepositoryProtocol: Sendable {
    func fetchUser(login: String) async -> Result<GitHubUser, GitHubError>
    func fetchUserRepositories(login: String, page: Int) async -> Result<[Repository], GitHubError>
}

final class GitHubRepository: GitHubRepositoryProtocol {
    private let httpClient: HTTPClient
    private let decoder: JSONDecoder
    
    init(httpClient: HTTPClient) {
        self.httpClient = httpClient
        self.decoder = JSONDecoder()
        
        // Configure date formatter for GitHub API
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss'Z'"
        formatter.timeZone = TimeZone(abbreviation: "UTC")
        decoder.dateDecodingStrategy = .formatted(formatter)
    }
    
    func fetchUser(login: String) async -> Result<GitHubUser, GitHubError> {
        let endpoint = GitHubEndpoint.user(login: login)
        
        let result = await httpClient.makeRequest(endpoint: endpoint)
        
        switch result {
        case .success(let data):
            do {
                let user = try decoder.decode(GitHubUserDTO.self, from: data)
                return .success(user.asDomain)
            } catch {
                return .failure(.decodingError(error.localizedDescription))
            }
        case .failure(let httpError):
            return .failure(mapHTTPError(httpError))
        }
    }
    
    func fetchUserRepositories(login: String, page: Int = 1) async -> Result<[Repository], GitHubError> {
        let endpoint = GitHubEndpoint.userRepositories(login: login, page: page)
        
        let result = await httpClient.makeRequest(endpoint: endpoint)
        
        switch result {
        case .success(let data):
            do {
                let repositories = try decoder.decode([RepositoryDTO].self, from: data)
                return .success(repositories.map { $0.asDomain })
            } catch {
                return .failure(.decodingError(error.localizedDescription))
            }
        case .failure(let httpError):
            return .failure(mapHTTPError(httpError))
        }
    }
    
    private func mapHTTPError(_ error: HTTPClientError) -> GitHubError {
        switch error {
        case .notFound:
            return .userNotFound
        case .rateLimited:
            return .rateLimitExceeded
        default:
            return .networkError(error)
        }
    }
}
