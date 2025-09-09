//
//  GitHubUserDTO.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 08.09.2025.
//

import Foundation

struct GitHubUserDTO: Codable {
    let id: Int
    let login: String
    let avatarUrl: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case login
        case avatarUrl = "avatar_url"
    }
}

extension GitHubUserDTO {
    var asDomain: GitHubUser {
        GitHubUser(
            login: login,
            avatarUrl: avatarUrl
        )
    }
}
