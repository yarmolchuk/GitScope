//
//  GitHubError.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 03.09.2025.
//

import Foundation

enum GitHubError: Error, LocalizedError {
    case userNotFound
    case rateLimitExceeded
    case networkError(HTTPClientError)
    case decodingError(String)
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .userNotFound:
            return "User not found"
        case .rateLimitExceeded:
            return "GitHub API rate limit exceeded. Please try again later."
        case .networkError(let httpError):
            return httpError.localizedDescription
        case .decodingError(let message):
            return "Failed to parse response: \(message)"
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}
