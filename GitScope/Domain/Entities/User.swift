//
//  User.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 01.09.2025.
//

import Foundation

struct GitHubUser: Identifiable, Hashable {
    let id = UUID()
    let login: String
    let avatarUrl: String
}


extension GitHubUser {
    static let mockOctocat = GitHubUser(
        login: "octocat",
        avatarUrl: "https://avatars.githubusercontent.com/u/583231"
    )
    
    static let mockApple = GitHubUser(
        login: "apple",
        avatarUrl: "https://avatars.githubusercontent.com/u/10639145"
    )

    static let mockTorvalds = GitHubUser(
        login: "torvalds",
        avatarUrl: "https://avatars.githubusercontent.com/u/1024025"
    )
}
