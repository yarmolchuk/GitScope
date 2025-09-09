//
//  RetryConfiguration.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 03.09.2025.
//

import Foundation

/// Configuration for retry behavior
struct RetryConfiguration: Sendable {
    let maxAttempts: Int
    let baseDelay: TimeInterval
    let maxDelay: TimeInterval
    let backoffMultiplier: Double
    let retryableStatusCodes: Set<Int>
    
    static let `default` = RetryConfiguration(
        maxAttempts: 3,
        baseDelay: 1.0,
        maxDelay: 10.0,
        backoffMultiplier: 2.0,
        retryableStatusCodes: [408, 429, 500, 502, 503, 504]
    )
    
    static let noRetry = RetryConfiguration(
        maxAttempts: 1,
        baseDelay: 0,
        maxDelay: 0,
        backoffMultiplier: 1.0,
        retryableStatusCodes: []
    )
}
