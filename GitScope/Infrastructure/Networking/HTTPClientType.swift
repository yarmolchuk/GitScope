//
//  HTTPClientType.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 03.09.2025.
//

import Foundation

// MARK: - Protocols

/// Protocol defining the interface for HTTP client functionality
protocol HTTPClientType: Actor {
    /// Performs an HTTP request for the given endpoint
    /// - Parameter endpoint: The endpoint configuration
    /// - Returns: Result containing either Data or HTTPClientError
    func makeRequest(endpoint: Endpoint) async -> Result<Data, HTTPClientError>
}
