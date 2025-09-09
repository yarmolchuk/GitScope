//
//  UserRowViewModel.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 01.09.2025.
//

import Foundation

final class UserRowViewModel: Identifiable, ObservableObject {
    @Published var user: GitHubUser
    @Published var route: Route?
    
    enum Route: Equatable {
        case deleteAlert
        case repositories
    }
    
    var id: GitHubUser.ID { self.user.id }
    var onDelete: () -> Void = {}
    
    init(user: GitHubUser) {
        self.user = user
    }
    
    func deleteButtonTapped() {
        route = .deleteAlert
    }
    
    func deleteConfirmationButtonTapped() {
        onDelete()
        route = nil
    }
    
    func showRepositories(isActive: Bool) {
        route = isActive ? .repositories : nil
    }
}
