//
//  AddUserViewModel.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 01.09.2025.
//

import Combine
import Foundation
import Dependencies

final class AddUserViewModel: ObservableObject, Identifiable {
    @Published var login: String = ""
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    
    private let invalidCharacters = CharacterSet(charactersIn: "!@#$%^&*")
    
    @Dependency(\.gitHubRepository) var gitHubRepository
    
    var isValid: Bool {
        !login.isEmpty &&
        login.count >= 3 &&
        login.rangeOfCharacter(from: invalidCharacters) == nil
    }
    
    var canAdd: Bool {
        isValid && !isLoading
    }
    
    init(login: String = "") {
        self.login = login
    }
    
    @MainActor
    func fetchUser() async -> GitHubUser? {
        guard isValid else {
            updateValidationError()
            return nil
        }
        
        isLoading = true
        errorMessage = nil
        
        let result = await gitHubRepository.fetchUser(login: login.trimmingCharacters(in: .whitespacesAndNewlines))
        
        isLoading = false
        
        switch result {
        case .success(let user):
            errorMessage = nil
            return user
        case .failure(let error):
            handleFetchError(error)
            return nil
        }
    }
    
    private func updateValidationError() {
        if login.isEmpty {
            errorMessage = nil
        } else if login.count < 3 {
            errorMessage = "Login must be at least 3 characters long"
        } else if login.rangeOfCharacter(from: invalidCharacters) != nil {
            errorMessage = "Login contains invalid characters"
        }
    }
    
    private func handleFetchError(_ error: GitHubError) {
        switch error {
        case .userNotFound:
            errorMessage = "User '\(login)' not found on GitHub"
        case .rateLimitExceeded:
            errorMessage = "GitHub API rate limit exceeded. Please try again later"
        case .networkError:
            errorMessage = "Network error. Please check your connection"
        case .decodingError(let description):
            errorMessage = "Data parsing error: \(description)"
        case .unknown(let description):
            errorMessage = "Unknown error: \(description)"
        }
    }
}
