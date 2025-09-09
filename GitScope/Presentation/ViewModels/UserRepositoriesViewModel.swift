//
//  UserRepositoriesViewModel.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 02.09.2025.
//

import Combine
import Foundation
import Dependencies
import IdentifiedCollections

// MARK: - Loading States

enum LoadingState: Equatable {
    case idle
    case loading
    case refreshing
    case loadingMore
    case success
    case failure(String)
    
    var isLoading: Bool {
        switch self {
        case .loading, .refreshing, .loadingMore:
            return true
        default:
            return false
        }
    }
    
    var errorMessage: String? {
        if case .failure(let message) = self {
            return message
        }
        return nil
    }
}

final class UserRepositoriesViewModel: ObservableObject {
    @Published private(set) var repositories: IdentifiedArrayOf<Repository>
    @Published private(set) var loadingState: LoadingState = .idle
    
    @Published var searchQuery = ""
    
    private let userLogin: String
    private var cancellables = Set<AnyCancellable>()
    
    private var currentPage = 1
    private let itemsPerPage = 30
    private var hasMorePages = true
    private var allRepositories = IdentifiedArrayOf<Repository>()
    
    @Dependency(\.gitHubRepository) var gitHubRepository
    
    var filteredRepositories: IdentifiedArrayOf<Repository> {
        guard !searchQuery.isEmpty else {
            return repositories
        }
        
        let filtered = repositories.filter { repo in
            repo.name.localizedCaseInsensitiveContains(searchQuery) ||
            repo.description?.localizedCaseInsensitiveContains(searchQuery) == true
        }
        
        return IdentifiedArrayOf(uniqueElements: filtered)
    }
    
    var isEmpty: Bool {
        repositories.isEmpty && loadingState == .success
    }
    
    var canLoadMore: Bool {
        hasMorePages && !loadingState.isLoading
    }
    
    // MARK: - Initialization
    
    init(
        userLogin: String,
        initialRepositories: IdentifiedArrayOf<Repository> = []
    ) {
        self.userLogin = userLogin
        self.repositories = initialRepositories
        self.allRepositories = initialRepositories
        
        setupSearchBinding()
    }
    
    // MARK: - Public Methods
    
    func loadRepositories() async {
        guard loadingState != .loading else { return }
        
        loadingState = .loading
        currentPage = 1
        hasMorePages = true
        
        await fetchRepositories(page: currentPage, isInitialLoad: true)
    }
    
    func refreshRepositories() async {
        guard !loadingState.isLoading else { return }
        
        loadingState = .refreshing
        currentPage = 1
        hasMorePages = true
        
        await fetchRepositories(page: currentPage, isInitialLoad: true)
    }
    
    func loadMoreRepositories() async {
        guard canLoadMore else { return }
        
        loadingState = .loadingMore
        currentPage += 1
        
        await fetchRepositories(page: currentPage, isInitialLoad: false)
    }
    
    func clearRepositories() {
        repositories.removeAll()
        allRepositories.removeAll()
        loadingState = .idle
        currentPage = 1
        hasMorePages = true
    }
    
    // MARK: - Private Methods
    
    private func setupSearchBinding() {
        $searchQuery
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }
    
    private func fetchRepositories(page: Int, isInitialLoad: Bool) async {
        let result = await gitHubRepository.fetchUserRepositories(login: userLogin, page: page)
        
        switch result {
        case .success(let fetchedRepos):
            await handleSuccessfulFetch(fetchedRepos, isInitialLoad: isInitialLoad)
            
        case .failure(let error):
            await handleFetchError(error, isInitialLoad: isInitialLoad)
        }
    }
    
    @MainActor
    private func handleSuccessfulFetch(_ fetchedRepos: [Repository], isInitialLoad: Bool) {
        let newRepos = IdentifiedArrayOf(uniqueElements: fetchedRepos)
        
        if isInitialLoad {
            allRepositories = newRepos
        } else {
            allRepositories.append(contentsOf: newRepos)
        }
        
        hasMorePages = fetchedRepos.count >= itemsPerPage
        applyFilters()
        loadingState = .success
    }
    
    @MainActor
    private func handleFetchError(_ error: GitHubError, isInitialLoad: Bool) {
        if !isInitialLoad {
            currentPage -= 1 // Rollback page increment
        }
        
        let errorMessage = mapErrorToUserFriendlyMessage(error)
        loadingState = .failure(errorMessage)
    }
    
    private func applyFilters() {
        var filtered = allRepositories
        
        // Apply search filter
        if !searchQuery.isEmpty {
            let filteredArray = filtered.filter { repo in
                repo.name.localizedCaseInsensitiveContains(searchQuery) ||
                repo.description?.localizedCaseInsensitiveContains(searchQuery) == true
            }
            filtered = IdentifiedArrayOf(uniqueElements: filteredArray)
        }
                
        repositories = IdentifiedArrayOf(uniqueElements: filtered)
    }
    
    private func mapErrorToUserFriendlyMessage(_ error: GitHubError) -> String {
        switch error {
        case .userNotFound:
            return "User not found. Please check the username."
        case .rateLimitExceeded:
            return "API rate limit exceeded. Please try again later."
        case .networkError(let httpError):
            switch httpError {
            case .networkUnavailable:
                return "No internet connection. Please check your connection and try again."
            case .requestTimeout:
                return "Request timed out. Please try again."
            default:
                return "Network error occurred. Please try again."
            }
        case .decodingError:
            return "Failed to load repositories. Please try again."
        case .unknown:
            return "An unexpected error occurred. Please try again."
        }
    }
}

// MARK: - Convenience Extensions

extension UserRepositoriesViewModel {
    
    /// Factory method for creating ViewModel with initial data
    static func withInitialData(
        userLogin: String,
        repositories: IdentifiedArrayOf<Repository>
    ) -> UserRepositoriesViewModel {
        let viewModel = UserRepositoriesViewModel(
            userLogin: userLogin,
            initialRepositories: repositories
        )
        viewModel.loadingState = .success
        return viewModel
    }
    
    /// Factory method for creating ViewModel that loads data immediately
    static func withAutoLoad(userLogin: String) -> UserRepositoriesViewModel {
        let viewModel = UserRepositoriesViewModel(userLogin: userLogin)

        Task {
            await viewModel.loadRepositories()
        }
        return viewModel
    }
}
