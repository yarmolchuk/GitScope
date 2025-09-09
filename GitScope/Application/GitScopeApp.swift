//
//  GitScopeApp.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 01.09.2025.
//

import SwiftUI

@main
struct GitScopeApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationView {
                UsersListView(viewModel: .init(users: [
                    .init(user: .mockOctocat),
                    .init(user: .mockApple),
                    .init(user: .mockTorvalds)
                ]))
            }
        }
    }
}
