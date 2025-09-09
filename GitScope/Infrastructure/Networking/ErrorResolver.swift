//
//  ErrorResolver.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 03.09.2025.
//

import Foundation

protocol ErrorResolver: Sendable {
    func resolve(_ error: Error) -> Error
}

struct DefaultErrorResolver: ErrorResolver {
    func resolve(_ error: Error) -> Error {
        error
    }
}
