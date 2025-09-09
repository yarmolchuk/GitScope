//
//  GitHubEndpoint.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 03.09.2025.
//

import Foundation

struct GitHubEndpoint: Endpoint {
    let url: URL
    let method: HTTPMethod
    let headers: [String: String]?
    let body: Data?
    let timeoutInterval: TimeInterval
    
    private init(
        path: String,
        method: HTTPMethod = .GET,
        headers: [String: String]? = nil,
        body: Data? = nil,
        timeoutInterval: TimeInterval = 30.0
    ) {
        self.url = URL(string: "https://api.github.com" + path)!
        self.method = method
        self.headers = headers
        self.body = body
        self.timeoutInterval = timeoutInterval
    }
    
    static func user(login: String) -> GitHubEndpoint {
        return GitHubEndpoint(path: "/users/\(login)")
    }
    
    static func userRepositories(login: String, page: Int = 1, perPage: Int = 30) -> GitHubEndpoint {
        return GitHubEndpoint(
            path: "/users/\(login)/repos?page=\(page)&per_page=\(perPage)&sort=updated"
        )
    }
}
