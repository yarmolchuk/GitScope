//
//  Endpoint.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 03.09.2025.
//

import Foundation

/// Protocol defining HTTP endpoint configuration
protocol Endpoint: Sendable {
    var url: URL { get }
    var method: HTTPMethod { get }
    var headers: [String: String]? { get }
    var body: Data? { get }
    var timeoutInterval: TimeInterval { get }
}

// MARK: - Default Endpoint Implementation

extension Endpoint {
    var method: HTTPMethod { .GET }
    var headers: [String: String]? { nil }
    var body: Data? { nil }
    var timeoutInterval: TimeInterval { 30.0 }
}
