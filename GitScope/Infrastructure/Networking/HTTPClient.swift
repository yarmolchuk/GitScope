//
//  HTTPClient.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 03.09.2025.
//

import Foundation
import os.log

/// Thread-safe HTTP client implementation using modern Swift concurrency
actor HTTPClient: HTTPClientType {
    
    // MARK: - Properties
    
    private let session: URLSession
    private let retryConfiguration: RetryConfiguration
    private let logger: Logger
    private let errorResolver: ErrorResolver
    
    // MARK: - Initialization
    
    init(
        session: URLSession = .shared,
        retryConfiguration: RetryConfiguration = .default,
        errorResolver: ErrorResolver,
        logger: Logger = Logger(subsystem: "com.gitscope.httpclient", category: "network")
    ) {
        self.session = session
        self.retryConfiguration = retryConfiguration
        self.errorResolver = errorResolver
        self.logger = logger
    }
    
    // MARK: - Public Methods
    
    func makeRequest(endpoint: Endpoint) async -> Result<Data, HTTPClientError> {
        logger.info("Starting request to: \(endpoint.url.absoluteString)")
        
        let request = buildURLRequest(from: endpoint)
        return await performRequestWithRetry(request: request, endpoint: endpoint)
    }
    
    // MARK: - Private Methods
    
    private func buildURLRequest(from endpoint: Endpoint) -> URLRequest {
        var request = URLRequest(url: endpoint.url)
        request.httpMethod = endpoint.method.rawValue
        request.timeoutInterval = endpoint.timeoutInterval
        
        // Set default headers
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("gzip, deflate", forHTTPHeaderField: "Accept-Encoding")
        
        // Add custom headers
        endpoint.headers?.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // Set body for applicable methods
        if let body = endpoint.body {
            request.httpBody = body
            if request.value(forHTTPHeaderField: "Content-Type") == nil {
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            }
        }
        
        return request
    }
    
    private func performRequestWithRetry(
        request: URLRequest,
        endpoint: Endpoint,
        attempt: Int = 1
    ) async -> Result<Data, HTTPClientError> {
        logger.debug("Attempt \(attempt)/\(self.retryConfiguration.maxAttempts) for: \(endpoint.url.absoluteString)")
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logger.error("Invalid response type received")
                return .failure(.invalidResponse)
            }
            
            logger.debug("Received response with status code: \(httpResponse.statusCode)")
            
            let validationResult = validateResponse(httpResponse, data: data)
            
            switch validationResult {
            case .success:
                logger.info("Request completed successfully")
                return .success(data)
                
            case .failure(let error):
                if shouldRetry(error: error, attempt: attempt) {
                    let delay = calculateDelay(for: attempt)
                    logger.warning("Request failed, retrying in \(delay)s. Error: \(error.localizedDescription)")
                    
                    try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                    return await performRequestWithRetry(
                        request: request,
                        endpoint: endpoint,
                        attempt: attempt + 1
                    )
                }
                
                logger.error("Request failed permanently: \(error.localizedDescription)")
                return .failure(error)
            }
            
        } catch {
            let mappedError = mapError(error)
            
            if shouldRetry(error: mappedError, attempt: attempt) {
                let delay = calculateDelay(for: attempt)
                logger.warning("Network error, retrying in \(delay)s. Error: \(error.localizedDescription)")
                
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                return await performRequestWithRetry(
                    request: request,
                    endpoint: endpoint,
                    attempt: attempt + 1
                )
            }
            
            logger.error("Network error (permanent): \(error.localizedDescription)")
            return .failure(mappedError)
        }
    }
    
    private func validateResponse(_ response: HTTPURLResponse, data: Data) -> Result<Void, HTTPClientError> {
        switch response.statusCode {
        case 200...299:
            return .success(())
        case 400:
            return .failure(.clientError(statusCode: 400))
        case 401:
            return .failure(.unauthorized)
        case 403:
            return .failure(.forbidden)
        case 404:
            return .failure(.notFound)
        case 408:
            return .failure(.requestTimeout)
        case 429:
            let retryAfter = extractRetryAfter(from: response)
            return .failure(.rateLimited(retryAfter: retryAfter))
        case 400...499:
            return .failure(.clientError(statusCode: response.statusCode))
        case 500...599:
            return .failure(.serverError(statusCode: response.statusCode))
        default:
            return .failure(.unknown(NSError(domain: "HTTPClient", code: response.statusCode)))
        }
    }
    
    private func mapError(_ error: Error) -> HTTPClientError {
        guard let urlError = error as? URLError else {
            return .unknown(error)
        }
        
        switch urlError.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
            return .networkUnavailable
        case .timedOut:
            return .requestTimeout
        case .badURL, .unsupportedURL:
            return .invalidURL
        case .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
            return .serverError(statusCode: 503)
        default:
            return .unknown(error)
        }
    }
    
    private func shouldRetry(error: HTTPClientError, attempt: Int) -> Bool {
        guard attempt < retryConfiguration.maxAttempts else { return false }
        
        switch error {
        case .networkUnavailable, .requestTimeout:
            return true
        case .serverError(let statusCode), .clientError(let statusCode):
            return retryConfiguration.retryableStatusCodes.contains(statusCode)
        case .rateLimited:
            return true
        default:
            return false
        }
    }
    
    private func calculateDelay(for attempt: Int) -> TimeInterval {
        let exponentialDelay = retryConfiguration.baseDelay * pow(retryConfiguration.backoffMultiplier, Double(attempt - 1))
        let jitteredDelay = exponentialDelay * (0.5 + Double.random(in: 0...0.5)) // Add jitter
        return min(jitteredDelay, retryConfiguration.maxDelay)
    }
    
    private func extractRetryAfter(from response: HTTPURLResponse) -> TimeInterval? {
        guard let retryAfterString = response.value(forHTTPHeaderField: "Retry-After") else {
            return nil
        }
        return TimeInterval(retryAfterString)
    }
}

// MARK: - Convenience Extensions

extension HTTPClient {
    /// Convenience method for creating a configured session
    static func production(errorResolver: ErrorResolver) -> HTTPClient {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30.0
        configuration.timeoutIntervalForResource = 60.0
        configuration.waitsForConnectivity = true
        configuration.allowsCellularAccess = true
        configuration.allowsConstrainedNetworkAccess = false
        configuration.allowsExpensiveNetworkAccess = true
        
        let session = URLSession(configuration: configuration)
        
        return HTTPClient(
            session: session,
            retryConfiguration: .default,
            errorResolver: errorResolver
        )
    }
    
    /// Convenience method for testing with no retry
    static func testing(errorResolver: ErrorResolver) -> HTTPClient {
        return HTTPClient(
            session: .shared,
            retryConfiguration: .noRetry,
            errorResolver: errorResolver
        )
    }
}
