//
//  Repository.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 02.09.2025.
//

import Foundation

struct Repository: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let description: String?
    let htmlUrl: String
    let `private`: Bool
}
