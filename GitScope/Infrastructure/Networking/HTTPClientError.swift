//
//  HTTPClientError.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 03.09.2025.
//

import Foundation

/// HTTP client specific errors
enum HTTPClientError: Error, Sendable, Equatable {
    case invalidURL
    case invalidResponse
    case networkUnavailable
    case requestTimeout
    case serverError(statusCode: Int)
    case clientError(statusCode: Int)
    case rateLimited(retryAfter: TimeInterval?)
    case unauthorized
    case forbidden
    case notFound
    case decodingError(String)
    case unknown(Error)
    
    static func == (lhs: HTTPClientError, rhs: HTTPClientError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL),
            (.invalidResponse, .invalidResponse),
            (.networkUnavailable, .networkUnavailable),
            (.requestTimeout, .requestTimeout),
            (.unauthorized, .unauthorized),
            (.forbidden, .forbidden),
            (.notFound, .notFound):
            return true
        case (.serverError(let lhsCode), .serverError(let rhsCode)),
            (.clientError(let lhsCode), .clientError(let rhsCode)):
            return lhsCode == rhsCode
        case (.rateLimited(let lhsRetry), .rateLimited(let rhsRetry)):
            return lhsRetry == rhsRetry
        case (.decodingError(let lhsMsg), .decodingError(let rhsMsg)):
            return lhsMsg == rhsMsg
        default:
            return false
        }
    }
}

extension HTTPClientError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The provided URL is invalid"
        case .invalidResponse:
            return "Received an invalid response from server"
        case .networkUnavailable:
            return "Network connection is unavailable"
        case .requestTimeout:
            return "Request timed out"
        case .serverError(let code):
            return "Server error occurred (HTTP \(code))"
        case .clientError(let code):
            return "Client error occurred (HTTP \(code))"
        case .rateLimited(let retryAfter):
            if let retryAfter = retryAfter {
                return "Rate limited. Retry after \(retryAfter) seconds"
            }
            return "Rate limited"
        case .unauthorized:
            return "Authentication required"
        case .forbidden:
            return "Access forbidden"
        case .notFound:
            return "Resource not found"
        case .decodingError(let message):
            return "Failed to decode response: \(message)"
        case .unknown(let error):
            return "Unknown error: \(error.localizedDescription)"
        }
    }
}
