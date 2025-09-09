//
//  RepositoryDTO.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 08.09.2025.
//

import Foundation

struct RepositoryDTO: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let description: String?
    let htmlUrl: String
    let `private`: Bool
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case htmlUrl = "html_url"
        case `private`
    }
}

extension RepositoryDTO {
    var asDomain: Repository {
        Repository(
            name: name,
            description: description,
            htmlUrl: htmlUrl,
            private: `private`
        )
    }
}
