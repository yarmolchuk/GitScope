//
//  UsersListViewModel.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 01.09.2025.
//

import Foundation
import IdentifiedCollections

final class UsersListViewModel: ObservableObject {
    @Published var users: IdentifiedArrayOf<UserRowViewModel>
    @Published var route: Route?
    
    enum Route: Equatable {
        case add(AddUserViewModel)
        case row(id: UserRowViewModel.ID, route: UserRowViewModel.Route)
        
        static func == (lhs: Self, rhs: Self) -> Bool {
            switch (lhs, rhs) {
            case let (.add(lhs), .add(rhs)):
                return lhs === rhs
            case let (.row(lhsId, lhsRoute), .row(rhsId, rhsRoute)):
                return lhsId == rhsId && lhsRoute == rhsRoute
            case (.add, .row), (.row, .add):
                return false
            }
        }
    }
    
    init(users: IdentifiedArrayOf<UserRowViewModel> = []) {
        self.users = []
        
        for viewModel in users {
            self.bind(userRowViewModel: viewModel)
        }
    }
    
    func delete(user: GitHubUser) {
        _ = users.remove(id: user.id)
    }
    
    @MainActor
    @discardableResult
    func add(user: GitHubUser) -> String? {
        guard !users.contains(where: { $0.user.login.lowercased() == user.login.lowercased() }) else {
            return "User '\(user.login)' is already in the list"
        }
        
        bind(userRowViewModel: .init(user: user))
        route = nil
        return nil
    }
    
    func addButtonTapped() {
        route = .add(
            .init(login: "")
        )
    }
    
    func cancelButtonTapped() {
        route = nil
    }
}

private extension UsersListViewModel {
    func bind(userRowViewModel: UserRowViewModel) {
        userRowViewModel.onDelete = { [weak self, user = userRowViewModel.user] in
            self?.delete(user: user)
        }
        
        userRowViewModel.$route
            .map { [id = userRowViewModel.id] route in
                route.map { Route.row(id: id, route: $0) }
            }
            .removeDuplicates()
            .dropFirst()
            .assign(to: &$route)
        
        $route
            .map { [id = userRowViewModel.id] route in
                guard
                    case let .row(id: routeRowId, route: route) = route,
                    routeRowId == id
                else { return nil }
                return route
            }
            .removeDuplicates()
            .assign(to: &userRowViewModel.$route)
        
        users.append(userRowViewModel)
    }
}
